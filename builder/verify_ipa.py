#!/usr/bin/env python3
"""Sanity checks for an assembled Free Fire IPA."""
import io
import plistlib
import sys
import zipfile

import machotool

APP = 'Payload/FreeFire.app'


def main(path):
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
        check('payload present', f'{APP}/Frameworks/Monite.dylib' in names)
        check('snapshot present', f'{APP}/blacksword.zip' in names)

        info = plistlib.loads(archive.read(f'{APP}/Info.plist'))
        check('bundle id', info.get('CFBundleIdentifier') == 'com.dts.freefireth',
              info.get('CFBundleIdentifier', ''))
        check('version', bool(info.get('CFBundleShortVersionString')),
              info.get('CFBundleShortVersionString', ''))

        launcher = archive.read(f'{APP}/FreeFire')
        macho = machotool.MachO(launcher)
        check('launcher loads payload', '@rpath/Monite.dylib' in macho.dylib_names())
        check('launcher rpath', '@executable_path/Frameworks' in macho.rpaths())

        for member in (f'{APP}/FreeFire', f'{APP}/Frameworks/Monite.dylib',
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

        snapshot = zipfile.ZipFile(io.BytesIO(archive.read(f'{APP}/blacksword.zip')))
        snapshot_names = snapshot.namelist()
        check('snapshot readable', len(snapshot_names) > 1000, f'{len(snapshot_names)} entries')
        check('snapshot is pristine', not any('Monite.dylib' in n for n in snapshot_names))
        check('snapshot has code resources', '_CodeSignature/CodeResources' in snapshot_names)

    width = max(len(name) for name, _, _ in checks)
    for name, ok, detail in checks:
        print(f'{"PASS" if ok else "FAIL"}  {name:<{width}}  {detail}')
    print(f'\n{len(checks) - len(failures)}/{len(checks)} checks passed')
    return 1 if failures else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1]))
