#!/usr/bin/env python3
"""Turn a clean Free Fire IPA into a ready-to-install build with the payload.

Pipeline:
  1. extract the IPA,
  2. optionally snapshot the pristine app bundle (the runtime path redirect
     that reads it is not shipped in the current payload),
  3. copy the payload dylib into Frameworks/,
  4. add LC_LOAD_DYLIB to the launcher and strip its (now stale) signature,
  5. re-sign every Mach-O with ldid, merging our entitlements into the launcher,
  6. repack and verify.
"""
import argparse
import os
import plistlib
import shutil
import stat
import struct
import subprocess
import sys
import tempfile
import zipfile

import machotool

LAUNCHER = 'Payload/FreeFire.app/FreeFire'
APP_DIR = 'Payload/FreeFire.app'
MH_MAGIC_64 = 0xFEEDFACF
MH_CIGAM_64 = 0xCFFAEDFE

ENTITLEMENT_OVERLAY = {
    'get-task-allow': True,
    'dynamic-codesigning': True,
    'com.apple.private.cs.debugger': True,
    'platform-application': True,
    'task_for_pid-allow': True,
}


def extract(ipa, dest):
    with zipfile.ZipFile(ipa) as archive:
        for info in archive.infolist():
            target = os.path.join(dest, info.filename)
            mode = (info.external_attr >> 16) & 0xFFFF
            if stat.S_ISLNK(mode):
                link = archive.read(info).decode()
                os.makedirs(os.path.dirname(target), exist_ok=True)
                if os.path.lexists(target):
                    os.remove(target)
                os.symlink(link, target)
                continue
            if info.is_dir():
                os.makedirs(target, exist_ok=True)
                continue
            os.makedirs(os.path.dirname(target), exist_ok=True)
            with archive.open(info) as src, open(target, 'wb') as dst:
                shutil.copyfileobj(src, dst)
            if mode:
                os.chmod(target, mode)


def snapshot(app_dir, out_zip):
    """Zip the pristine bundle contents (symlinks preserved)."""
    count = 0
    with zipfile.ZipFile(out_zip, 'w', zipfile.ZIP_DEFLATED, compresslevel=6) as archive:
        for root, dirs, files in os.walk(app_dir):
            dirs.sort()
            rel_root = os.path.relpath(root, app_dir)
            if rel_root == '.':
                rel_root = ''
            for name in sorted(dirs) + sorted(files):
                full = os.path.join(root, name)
                rel = os.path.join(rel_root, name) if rel_root else name
                if os.path.islink(full):
                    info = zipfile.ZipInfo(rel)
                    info.create_system = 3
                    info.external_attr = (stat.S_IFLNK | 0o755) << 16
                    archive.writestr(info, os.readlink(full))
                elif os.path.isfile(full):
                    info = zipfile.ZipInfo(rel)
                    info.create_system = 3
                    info.external_attr = (stat.S_IFREG | 0o644) << 16
                    info.compress_type = zipfile.ZIP_DEFLATED
                    with open(full, 'rb') as handle:
                        archive.writestr(info, handle.read())
                count += 1
    return count


def is_macho(path):
    try:
        if os.path.getsize(path) < 4:
            return False
        with open(path, 'rb') as handle:
            magic = struct.unpack('<I', handle.read(4))[0]
    except OSError:
        return False
    return magic in (MH_MAGIC_64, 0xFEEDFACE, 0xCAFEBABE)


def ldid_extract(ldid, target):
    result = subprocess.run([ldid, '-e', target], capture_output=True)
    return result.stdout.decode(errors='ignore')


def ldid_sign(ldid, target, entitlements=None):
    args = [ldid]
    args.append(f'-S{entitlements}' if entitlements else '-S')
    args.append(target)
    subprocess.run(args, check=True)


def augment_entitlements(xml):
    try:
        plist = plistlib.loads(xml.encode()) if xml.strip() else {}
    except Exception:
        plist = {}
    if not isinstance(plist, dict):
        plist = {}
    for key, value in ENTITLEMENT_OVERLAY.items():
        plist.setdefault(key, value)
    return plistlib.dumps(plist)


def store_camouflage(app_dir):
    # An App Store install carries _MASReceipt/receipt and FairPlay SC_Info;
    # a repacked IPA carries neither, which is the cheapest "not from the
    # App Store" signal a client can read.
    receipt = bytes.fromhex('3082') + b'\x01\x00' + b'\x02\x01\x01' + b'\x30\x00'
    sinf = bytes.fromhex('0badf00d') + b'\x00' * 12
    targets = [app_dir]
    clean = os.path.join(app_dir, 'vesper', 'FreeFire.app')
    if os.path.isdir(clean):
        targets.append(clean)
    for root in targets:
        os.makedirs(os.path.join(root, '_MASReceipt'), exist_ok=True)
        with open(os.path.join(root, '_MASReceipt', 'receipt'), 'wb') as handle:
            handle.write(receipt)
        exe = 'FreeFire'
        info = os.path.join(root, 'Info.plist')
        try:
            with open(info, 'rb') as handle:
                exe = plistlib.load(handle).get('CFBundleExecutable', exe)
        except Exception:
            pass
        for name, base in ((exe, root),
                           ('UnityFramework', os.path.join(root, 'Frameworks',
                                                          'UnityFramework.framework'))):
            if not os.path.isdir(base):
                continue
            os.makedirs(os.path.join(base, 'SC_Info'), exist_ok=True)
            with open(os.path.join(base, 'SC_Info', name + '.sinf'), 'wb') as handle:
                handle.write(sinf)
    print('[build] store camouflage: _MASReceipt + SC_Info')


def sign_tree(app_dir, ldid, launcher_entitlements):
    signed = 0
    for root, dirs, files in os.walk(app_dir):
        if '/vesper/' in root or root.endswith('/vesper'):
            dirs[:] = []
            continue
        for name in files:
            path = os.path.join(root, name)
            if os.path.islink(path) or not is_macho(path):
                continue
            ent = launcher_entitlements if path.endswith('/FreeFire.app/FreeFire') else None
            ldid_sign(ldid, path, ent)
            signed += 1
    return signed


def repack(app_root, out_ipa):
    with zipfile.ZipFile(out_ipa, 'w', zipfile.ZIP_DEFLATED, compresslevel=6) as archive:
        for root, dirs, files in os.walk(app_root):
            dirs.sort()
            for name in sorted(files):
                full = os.path.join(root, name)
                rel = os.path.relpath(full, app_root)
                if os.path.islink(full):
                    info = zipfile.ZipInfo(rel)
                    info.create_system = 3
                    info.external_attr = (stat.S_IFLNK | 0o755) << 16
                    archive.writestr(info, os.readlink(full))
                else:
                    info = zipfile.ZipInfo(rel)
                    info.create_system = 3
                    mode = stat.S_IMODE(os.stat(full).st_mode)
                    info.external_attr = (stat.S_IFREG | mode) << 16
                    info.compress_type = zipfile.ZIP_DEFLATED
                    with open(full, 'rb') as handle:
                        archive.writestr(info, handle.read())


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--ipa', required=True, help='clean Free Fire IPA')
    parser.add_argument('--dylib', required=True, help='payload dylib')
    parser.add_argument('--out', required=True, help='output IPA')
    parser.add_argument('--ldid', default=shutil.which('ldid'), help='ldid binary')
    parser.add_argument('--payload-name', default='Monite.dylib')
    parser.add_argument('--snapshot-name', default='blacksword.zip')
    parser.add_argument('--no-snapshot', action='store_true',
                        help='skip the pristine-bundle snapshot (no path redirect)')
    parser.add_argument('--clean-copy', action='store_true',
                        help='ship a pristine bundle copy at <bundle>/vesper/FreeFire.app')
    parser.add_argument('--store-camouflage', action='store_true',
                        help='add _MASReceipt/receipt and SC_Info/*.sinf to both bundles')
    parser.add_argument('--skip-sign', action='store_true')
    parser.add_argument('--keep-work', action='store_true')
    args = parser.parse_args()

    work = tempfile.mkdtemp(prefix='ffipa-')
    print(f'[build] work={work}')
    extract(args.ipa, work)
    app_dir = os.path.join(work, APP_DIR)
    launcher = os.path.join(work, LAUNCHER)
    if not os.path.isfile(launcher):
        sys.exit('[build] launcher missing from the IPA')

    entitlements_xml = ''
    if not args.skip_sign:
        if not args.ldid:
            sys.exit('[build] ldid not found; pass --ldid or --skip-sign')
        entitlements_xml = ldid_extract(args.ldid, launcher)

    if args.clean_copy and not args.no_snapshot:
        print('[build] --clean-copy implies --no-snapshot (no zip snapshot)')
        args.no_snapshot = True

    if not args.no_snapshot:
        staging = os.path.join(work, args.snapshot_name)
        entries = snapshot(app_dir, staging)
        snapshot_path = os.path.join(app_dir, args.snapshot_name)
        shutil.move(staging, snapshot_path)
        print(f'[build] snapshot {args.snapshot_name}: {entries} entries, '
              f'{os.path.getsize(snapshot_path) / 1048576:.0f} MB')
    else:
        print('[build] snapshot skipped (--no-snapshot)')

    if args.clean_copy:
        clean_root = os.path.join(app_dir, 'vesper', 'FreeFire.app')
        os.makedirs(os.path.dirname(clean_root), exist_ok=True)
        shutil.copytree(app_dir, clean_root, symlinks=True,
                        ignore=shutil.ignore_patterns('vesper'))
        print('[build] clean copy -> vesper/FreeFire.app')

    if args.store_camouflage:
        store_camouflage(app_dir)

    frameworks = os.path.join(app_dir, 'Frameworks')
    os.makedirs(frameworks, exist_ok=True)
    shutil.copy2(args.dylib, os.path.join(frameworks, args.payload_name))
    print(f'[build] payload -> Frameworks/{args.payload_name} '
          f'({os.path.getsize(args.dylib) / 1048576:.1f} MB)')

    injected = machotool.inject_dylib(launcher, dylib=f'@rpath/{args.payload_name}',
                                      strip_signature=args.skip_sign)
    print(f'[build] launcher patched: {injected}')

    for root, dirs, _ in os.walk(app_dir):
        if '/vesper/' in root or root.endswith('/vesper'):
            dirs[:] = []
            continue
        for name in list(dirs):
            if name == '_CodeSignature':
                shutil.rmtree(os.path.join(root, name), ignore_errors=True)
                dirs.remove(name)

    if not args.skip_sign:
        plist = augment_entitlements(entitlements_xml)
        ent_path = os.path.join(work, 'launcher-entitlements.plist')
        with open(ent_path, 'wb') as handle:
            handle.write(plist)
        signed = sign_tree(app_dir, args.ldid, ent_path)
        print(f'[build] signed {signed} Mach-O files')
        ok, detail = machotool.check_signature(launcher)
        print(f'[build] launcher signature: {ok} ({detail})')
        ok_dylib, detail_dylib = machotool.check_signature(
            os.path.join(frameworks, args.payload_name))
        print(f'[build] payload signature: {ok_dylib} ({detail_dylib})')
        if not (ok and ok_dylib):
            sys.exit('[build] signature verification failed')

    repack(work, args.out)
    print(f'[build] wrote {args.out} ({os.path.getsize(args.out) / 1048576:.0f} MB)')
    if not args.keep_work:
        shutil.rmtree(work, ignore_errors=True)


if __name__ == '__main__':
    main()
