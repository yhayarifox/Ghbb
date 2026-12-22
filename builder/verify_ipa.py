#!/usr/bin/env python3
"""Sanity checks for an assembled Free Fire IPA."""
import io
import plistlib
import sys
import zipfile

import machotool

APP = 'Payload/FreeFire.app'


def main(path, deep=False, payload_name='BlackSword.dylib', snapshot_name='blacksword.zip',
         clean_copy=False):
    failures = []
    checks = []

    def check(name, ok, detail=''):
        checks.append((name, ok, detail))
        if not ok:
            failures.append(name)

    with zipfile.ZipFile(path) as archive:
        names = set(archive.namelist())
        check('bundle present', f'{APP}/Info.plist' in names)
        check('launcher present', f'{APP}/FreeFire' in names)
        has_snapshot = f'{APP}/{snapshot_name}' in names
        check('payload present', f'{APP}/Frameworks/{payload_name}' in names)
        if has_snapshot:
            check('snapshot present', True)
        if clean_copy:
            check('clean container', f'{APP}/vesper/FreeFire.app/FreeFire' in names)

        info = plistlib.loads(archive.read(f'{APP}/Info.plist'))
        check('bundle id', info.get('CFBundleIdentifier') == 'com.dts.freefireth',
              info.get('CFBundleIdentifier', ''))
        check('version', bool(info.get('CFBundleShortVersionString')),
              info.get('CFBundleShortVersionString', ''))

        launcher = archive.read(f'{APP}/FreeFire')
        macho = machotool.MachO(launcher)
        check('launcher loads payload', f'@rpath/{payload_name}' in macho.dylib_names())
        check('launcher rpath', '@executable_path/Frameworks' in macho.rpaths())

        for member in (f'{APP}/FreeFire', f'{APP}/Frameworks/{payload_name}',
                       f'{APP}/Frameworks/UnityFramework.framework/UnityFramework'):
            if member not in names:
                check(f'signed {member.rsplit("/", 1)[-1]}', False, 'missing')
                continue
            data = archive.read(member)
            handle = f'/tmp/verify-{member.rsplit("/", 1)[-1]}'
            with open(handle, 'wb') as out:
                out.write(data)
            ok, detail = machotool.check_signature(handle)
            check(f'signed {member.rsplit("/", 1)[-1]}', ok, detail)

        if has_snapshot:
            snapshot = zipfile.ZipFile(io.BytesIO(archive.read(f'{APP}/{snapshot_name}')))
            snapshot_names = snapshot.namelist()
            check('snapshot readable', len(snapshot_names) > 1000, f'{len(snapshot_names)} entries')
            check('snapshot is pristine', not any(payload_name in n for n in snapshot_names))
            check('snapshot has code resources', '_CodeSignature/CodeResources' in snapshot_names)

        if deep and has_snapshot:
            import os
            import tempfile
            stage = tempfile.mkdtemp(prefix='verify-deep-')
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
            launcher_min = machotool.min_os_version(f'{stage}/FreeFire')
            check('snapshot launcher min iOS', launcher_min in ('15.0', '14.0', '13.0'), launcher_min)

    payload_min = machotool.min_os_version(f'/tmp/verify-{payload_name}')
    check('payload min iOS', payload_min is not None and payload_min <= '15.0', payload_min or 'unknown')

    width = max(len(name) for name, _, _ in checks)
    for name, ok, detail in checks:
        print(f'{"PASS" if ok else "FAIL"}  {name:<{width}}  {detail}')
    print(f'\n{len(checks) - len(failures)}/{len(checks)} checks passed')
    return 1 if failures else 0


if __name__ == '__main__':
    argv = sys.argv[1:]
    deep = '--deep' in argv
    payload = 'BlackSword.dylib'
    if '--payload-name' in argv:
        payload = argv[argv.index('--payload-name') + 1]
    clean_copy = '--clean-copy' in argv
    positional = [v for v in argv if not v.startswith('--')]
    if payload in positional:
        positional.remove(payload)
    if not positional:
        print('usage: verify_ipa.py <ipa> [--deep] [--payload-name NAME]')
        sys.exit(2)
    sys.exit(main(positional[0], deep=deep, payload_name=payload, clean_copy=clean_copy))
