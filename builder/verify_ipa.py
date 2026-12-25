#!/usr/bin/env python3
"""Sanity checks for an assembled Free Fire IPA."""
import hashlib
import io
import os
import plistlib
import shutil
import sys
import tempfile
import zipfile

import machotool

APP = 'Payload/FreeFire.app'
CLEAN_APP = f'{APP}/.cache/FreeFire.app'
CLEAN_LAUNCHER_SHA256 = '2a9005c4dedc5e32aaec092f347204440497dc7d4aca81b54551cb86e3ba7ad1'
CLEAN_UF_SHA256 = 'bc4285f358aa495110cd67ec1557704fe05c3fbfd30f46067b103254b6303be6'
CLEAN_DATADOME_SHA256 = '3d339d31359d25bfd0f596bb3e9fc01549a72d518f82d9d996975235a517f32b'
CLEAN_SWIFT_SHA256 = '847c25e95d8c1928004be876ce97e4042ab034ce5996aab0a2f0f01bf2e70d73'
CLEAN_MACHOS = (
    'FreeFire',
    'Frameworks/UnityFramework.framework/UnityFramework',
    'Frameworks/DataDomeSDK.framework/DataDomeSDK',
    'Frameworks/libswift_Concurrency.dylib',
)
ORIGINAL_ENTITLEMENTS = (
    b'com.apple.developer.devicecheck.appattest-environment',
    b'com.apple.developer.declared-age-range',
    b'com.apple.developer.team-identifier',
    b'application-identifier',
    b'com.apple.developer.applesignin',
    b'aps-environment',
    b'com.apple.developer.game-center',
    b'com.apple.developer.associated-domains',
    b'com.apple.security.application-groups',
    b'com.apple.private.memory.legacy_footprint',
)
DEBUG_ENTITLEMENTS = (
    b'get-task-allow',
    b'dynamic-codesigning',
    b'com.apple.private.cs.debugger',
    b'platform-application',
    b'task_for_pid-allow',
)


def main(path, deep=False, payload_name='libFFRuntime.dylib', snapshot_name='blacksword.zip',
         clean_copy=False):
    failures = []
    checks = []
    stage = tempfile.mkdtemp(prefix='verify-ipa-')
    payload_path = None

    def check(name, ok, detail=''):
        checks.append((name, ok, detail))
        if not ok:
            failures.append(name)

    try:
        with zipfile.ZipFile(path) as archive:
            names = set(archive.namelist())
            check('bundle present', f'{APP}/Info.plist' in names)
            check('launcher present', f'{APP}/FreeFire' in names)
            has_snapshot = f'{APP}/{snapshot_name}' in names
            payload_member = f'{APP}/Frameworks/{payload_name}'
            check('payload present', payload_member in names)
            if has_snapshot:
                check('snapshot present', True)

            info = plistlib.loads(archive.read(f'{APP}/Info.plist'))
            check('bundle id', info.get('CFBundleIdentifier') == 'com.dts.freefireth',
                  info.get('CFBundleIdentifier', ''))
            check('version', bool(info.get('CFBundleShortVersionString')),
                  info.get('CFBundleShortVersionString', ''))

            check('no legacy entries', not any(
                'vesper' in n.lower() or 'blacksword' in n.lower() for n in names))
            check('no fake store metadata', not any(
                n.endswith('/_MASReceipt') or '/_MASReceipt/' in n or
                n.endswith('/SC_Info') or '/SC_Info/' in n for n in names))

            launcher = archive.read(f'{APP}/FreeFire')
            macho = machotool.MachO(launcher)
            check('launcher loads payload', f'@rpath/{payload_name}' in macho.dylib_names())
            check('launcher rpath', '@executable_path/Frameworks' in macho.rpaths())
            check('launcher original entitlements',
                  all(key in launcher for key in ORIGINAL_ENTITLEMENTS))
            check('launcher no debug entitlements',
                  not any(key in launcher for key in DEBUG_ENTITLEMENTS))

            clean_launcher_member = f'{CLEAN_APP}/FreeFire'
            clean_uf_member = f'{CLEAN_APP}/Frameworks/UnityFramework.framework/UnityFramework'
            if clean_copy:
                check('clean container', clean_launcher_member in names)
                check('clean UnityFramework', clean_uf_member in names)
                clean_entries = [n for n in names if n.startswith(CLEAN_APP + '/')]
                for bad in (payload_name, 'BlackSword', '/vesper'):
                    hits = [n for n in clean_entries if bad in n]
                    check(f'clean container has no {bad.strip("/")}', not hits,
                          hits[0] if hits else '')
                nested = [n for n in names if n.startswith(CLEAN_APP + '/.cache/')]
                check('clean container not recursive', not nested, nested[0] if nested else '')
                if clean_launcher_member in names:
                    clean_launcher = archive.read(clean_launcher_member)
                    check('clean launcher pristine',
                          hashlib.sha256(clean_launcher).hexdigest() == CLEAN_LAUNCHER_SHA256)
                    clean_launcher_macho = machotool.MachO(clean_launcher)
                    check('clean launcher has no payload',
                          not any(payload_name in n for n in clean_launcher_macho.dylib_names()))
                if clean_uf_member in names:
                    clean_uf = archive.read(clean_uf_member)
                    check('clean UnityFramework pristine',
                          hashlib.sha256(clean_uf).hexdigest() == CLEAN_UF_SHA256)
                    clean_uf_macho = machotool.MachO(clean_uf)
                    check('clean UnityFramework has no payload',
                          not any(payload_name in n for n in clean_uf_macho.dylib_names()))
                clean_aux = {
                    'Frameworks/DataDomeSDK.framework/DataDomeSDK': CLEAN_DATADOME_SHA256,
                    'Frameworks/libswift_Concurrency.dylib': CLEAN_SWIFT_SHA256,
                }
                for rel, want in clean_aux.items():
                    member = f'{CLEAN_APP}/{rel}'
                    if member in names:
                        got = hashlib.sha256(archive.read(member)).hexdigest()
                        check(f'clean {rel.rsplit("/", 1)[-1]} pristine', got == want)
                    else:
                        check(f'clean {rel.rsplit("/", 1)[-1]} pristine', False, 'missing')
                rel_entries = sorted(n[len(CLEAN_APP) + 1:] for n in clean_entries)
                allowed = [
                    rel for rel in rel_entries
                    if rel in CLEAN_MACHOS or '_CodeSignature' in rel.split('/')
                ]
                check('clean container slim',
                      bool(rel_entries) and len(allowed) == len(rel_entries),
                      f'{len(rel_entries)} entries, {len(rel_entries) - len(allowed)} unexpected')
                check('clean container has signature files',
                      '_CodeSignature/CodeResources' in rel_entries)

            for member in (f'{APP}/FreeFire', payload_member,
                           f'{APP}/Frameworks/UnityFramework.framework/UnityFramework'):
                label = member.rsplit('/', 1)[-1]
                if member not in names:
                    check(f'signed {label}', False, 'missing')
                    continue
                data = archive.read(member)
                handle = os.path.join(stage, f'sign-{label}')
                with open(handle, 'wb') as out:
                    out.write(data)
                ok, detail = machotool.check_signature(handle)
                check(f'signed {label}', ok, detail)
                if member == payload_member:
                    payload_path = handle

            if has_snapshot:
                snapshot = zipfile.ZipFile(io.BytesIO(archive.read(f'{APP}/{snapshot_name}')))
                snapshot_names = snapshot.namelist()
                check('snapshot readable', len(snapshot_names) > 1000,
                      f'{len(snapshot_names)} entries')
                check('snapshot is pristine', not any(payload_name in n for n in snapshot_names))
                check('snapshot has code resources', '_CodeSignature/CodeResources' in snapshot_names)

            if deep and has_snapshot:
                entries = snapshot.infolist()
                written = 0
                for entry in entries:
                    if entry.is_dir():
                        continue
                    target = os.path.join(stage, entry.filename)
                    os.makedirs(os.path.dirname(target), exist_ok=True)
                    with snapshot.open(entry) as source, open(target, 'wb') as sink:
                        while True:
                            chunk = source.read(1 << 20)
                            if not chunk:
                                break
                            sink.write(chunk)
                    written += 1
                check('snapshot extracts', written == len([e for e in entries if not e.is_dir()]),
                      f'{written} files')
                launcher_min = machotool.min_os_version(os.path.join(stage, 'FreeFire'))
                check('snapshot launcher min iOS', launcher_min in ('15.0', '14.0', '13.0'),
                      launcher_min)

        if payload_path and os.path.isfile(payload_path):
            payload_min = machotool.min_os_version(payload_path)
            check('payload min iOS', payload_min is not None and payload_min <= '15.0',
                  payload_min or 'unknown')
        else:
            check('payload min iOS', False, 'payload missing')
    finally:
        shutil.rmtree(stage, ignore_errors=True)

    width = max(len(name) for name, _, _ in checks)
    for name, ok, detail in checks:
        print(f'{"PASS" if ok else "FAIL"}  {name:<{width}}  {detail}')
    print(f'\n{len(checks) - len(failures)}/{len(checks)} checks passed')
    return 1 if failures else 0


if __name__ == '__main__':
    argv = sys.argv[1:]
    deep = '--deep' in argv
    payload = 'libFFRuntime.dylib'
    if '--payload-name' in argv:
        payload = argv[argv.index('--payload-name') + 1]
    clean_copy = '--clean-copy' in argv
    positional = [v for v in argv if not v.startswith('--')]
    if payload in positional:
        positional.remove(payload)
    if not positional:
        print('usage: verify_ipa.py <ipa> [--deep] [--clean-copy] [--payload-name NAME]')
        sys.exit(2)
    sys.exit(main(positional[0], deep=deep, payload_name=payload, clean_copy=clean_copy))
