#!/usr/bin/env python3
# AHC Diary
# Copyright (C) 2026 The AHC Diary authors
# SPDX-License-Identifier: GPL-3.0-or-later
# This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

"""Проверява готовите release APK. Вика се от tool/release.sh.

Изход 1, ако нещо не е наред. Търсят се и лични неща: имейли, пътища от домашна
папка и имената от ~/.config/diary-private.txt (по едно на ред; файлът е извън
хранилището и съдържанието му не се отпечатва).
"""

import argparse
import json
import os
import re
import struct
import subprocess
import sys
import tempfile
import zipfile
import zlib
from pathlib import Path

PERMISSIONS = {
    'android.permission.POST_NOTIFICATIONS',
    'android.permission.SCHEDULE_EXACT_ALARM',
    'android.permission.RECEIVE_BOOT_COMPLETED',
    'android.permission.VIBRATE',
    'android.permission.USE_BIOMETRIC',
    'android.permission.USE_FINGERPRINT',
    'android.permission.CAMERA',
    'android.permission.RECORD_AUDIO',
    # Идва от androidx.core и е само за самото приложение.
    'org.ahcbg.diary.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION',
}
EXPORTED = {
    'org.ahcbg.diary.MainActivity',
    'org.ahcbg.diary.OpenArchiveActivity',
    'org.ahcbg.diary.QuickRecordTile',
}
# Dart пише вътрешните имена като „_File@16069316.name“: домейн само от цифри.
EMAIL = re.compile(
    rb'[A-Za-z0-9._%+-]{2,40}@(?!\d+\.)[A-Za-z0-9-]{2,40}(?:\.[A-Za-z0-9-]{2,20}){0,2}'
    rb'\.[A-Za-z]{2,10}(?![A-Za-z0-9.])')
HOME = re.compile(rb'(?:/home/|/Users/|/root/|C:\\Users\\)[\x21-\x7e]{1,120}')
PROPRIETARY = (
    'com/google/android/gms/', 'com/google/firebase/', 'com/google/android/play/',
    'com/google/mlkit/', 'com/crashlytics/')
TESTS = ('org/junit/', 'junit/', 'org/mockito/', 'org/json/')
KNOWN_GRADLE = (
    'androidx.', 'org.jetbrains', 'com.google.code.gson', 'com.google.crypto.tink',
    'com.google.guava', 'com.google.code.findbugs', 'com.google.errorprone',
    'com.google.protobuf', 'com.google.j2objc', 'com.getkeepsafe', 'io.flutter',
    'org.jspecify')

# Имената отпреди 23.12.2026.
OLD_NAMES = ('ahceurope', 'diary_for_ahc')

problems = []


def bad(text):
    problems.append(text)
    print('  ПРОБЛЕМ:', text)


def run(*command):
    return subprocess.run(command, capture_output=True, text=True, check=True).stdout


def manifest(aapt2, apk):
    print(' манифест')
    permissions = set(re.findall(r"uses-permission[^:]*: name='([^']+)'",
                                 run(aapt2, 'dump', 'permissions', apk)))
    print('  разрешения:', ', '.join(sorted(p.rsplit('.', 1)[1] for p in permissions)))
    for extra in sorted(permissions - PERMISSIONS):
        bad(f'неочаквано разрешение {extra}')
    for missing in sorted(PERMISSIONS - permissions):
        bad(f'липсва разрешение {missing}')
    tree = run(aapt2, 'dump', 'xmltree', '--file', 'AndroidManifest.xml', apk)
    for attribute in ('debuggable', 'testOnly', 'usesCleartextTraffic'):
        if re.search(rf':{attribute}\(\w+\)=true', tree):
            bad(f'{attribute} е включено')
    if not re.search(r':allowBackup\(\w+\)=false', tree):
        bad('allowBackup не е изключен')
    parts, tag = [], None
    for line in tree.splitlines():
        if found := re.search(r'E: (\S+)', line):
            tag = found[1]
            if tag in ('activity', 'service', 'receiver', 'provider', 'activity-alias'):
                parts.append({})
        elif parts and tag in ('activity', 'service', 'receiver', 'provider',
                               'activity-alias'):
            if found := re.search(r':(name|exported|permission)\(\w+\)="?([^"\s]+)', line):
                parts[-1].setdefault(found[1], found[2])
    for part in parts:
        if part.get('exported') != 'true':
            continue
        guard = part.get('permission')
        print(f"  изнесен: {part['name']}" + (f' (пази го {guard})' if guard else ''))
        # Разрешението DUMP имат само adb и системата.
        if part['name'] not in EXPORTED and guard != 'android.permission.DUMP':
            bad(f"неочаквано изнесен {part['name']}")
    badging = run(aapt2, 'dump', 'badging', apk)
    for line in badging.splitlines():
        if re.match(r"package:|minSdk|sdkVersion|targetSdk|native-code", line):
            print(' ', line[:150])


def load_alignments(data):
    """Подравняването на всеки LOAD сегмент в ELF, 32 и 64 бита."""
    wide = data[4] == 2
    start, = struct.unpack_from('<Q' if wide else '<I', data, 32 if wide else 28)
    size, count = struct.unpack_from('<HH', data, 54 if wide else 42)
    for index in range(count):
        at = start + index * size
        if struct.unpack_from('<I', data, at)[0] == 1:
            yield struct.unpack_from('<Q' if wide else '<I', data,
                                     at + (48 if wide else 28))[0]


def native(archive, apk, zipalign, readelf):
    print(' native')
    for info in archive.infolist():
        if not info.filename.endswith('.so'):
            continue
        data = archive.read(info)
        align = min(load_alignments(data))
        with tempfile.NamedTemporaryFile(suffix='.so') as file:
            file.write(data)
            file.flush()
            comment = run(readelf, '-p', '.comment', file.name)
            sections = run(readelf, '-S', '-W', file.name)
        built = sorted(set(re.findall(r'(?:clang version|LLD|GCC:)[^\n(]*', comment)))
        print(f'  {info.filename}: {info.file_size / 1e6:.2f} MB, LOAD {align // 1024} KB; '
              + ('; '.join(b.strip() for b in built) or 'без .comment'))
        if '64' in info.filename.split('/')[1] and align < 16384:
            bad(f'{info.filename}: не е за страници от 16 KB')
        if '.debug_info' in sections:
            bad(f'{info.filename}: има .debug_info')
    done = subprocess.run([zipalign, '-c', '-P', '16', '4', apk], capture_output=True)
    print('  zipalign за 16 KB:', 'да' if done.returncode == 0 else 'не')
    if done.returncode:
        bad('APK не е подравнен на 16 KB')


def class_names(archive):
    """Имената на всички класове, определени в dex файловете."""
    names = set()
    for info in archive.infolist():
        if not re.fullmatch(r'classes\d*\.dex', info.filename):
            continue
        dex = archive.read(info)
        strings_at, = struct.unpack_from('<I', dex, 60)
        types_at, = struct.unpack_from('<I', dex, 68)
        count, defs_at = struct.unpack_from('<II', dex, 96)
        for index in range(count):
            kind, = struct.unpack_from('<I', dex, defs_at + index * 32)
            text, = struct.unpack_from('<I', dex, types_at + kind * 4)
            at, = struct.unpack_from('<I', dex, strings_at + text * 4)
            while dex[at] & 0x80:
                at += 1
            at += 1
            name = dex[at:dex.index(b'\0', at)].decode('utf-8', 'replace')
            names.add(name.removeprefix('L').removesuffix(';'))
    return names


def original_names(names, mapping):
    """R8 преименува класовете; истинските имена са в mapping.txt."""
    old = {}
    if mapping:
        for line in Path(mapping).read_text().splitlines():
            if found := re.fullmatch(r'(\S+) -> (\S+):', line):
                old[found[2].replace('.', '/')] = found[1].replace('.', '/')
    return {old.get(name, name) for name in names}


def contents(archive, private, mapping):
    print(' съдържание')
    names = original_names(class_names(archive), mapping)
    print(f'  класове: {len(names)}')
    for prefix in PROPRIETARY + TESTS:
        if found := sorted(n for n in names if n.startswith(prefix)):
            bad(f'{prefix}: {len(found)} класа, например {found[0]}')
    for prefix in ('javax/annotation/', 'net/jcip/', 'edu/umd/'):
        found = sorted(n for n in names if n.startswith(prefix))
        print(f'  {prefix} (jsr305): {len(found)} {found[:4]}')
    emails, homes, secret = {}, {}, {}
    for info in archive.infolist():
        data = archive.read(info)
        if info.filename.endswith('NOTICES.Z'):
            data = zlib.decompress(data, 31)
        if info.filename.endswith('libapp.so'):
            # Dart пази низ с кирилица в по два байта на знак.
            data += b'\n' + data.replace(b'\0', b'')
        for match in EMAIL.findall(data):
            emails.setdefault(match.decode(), set()).add(info.filename)
        for match in HOME.findall(data):
            homes.setdefault(match.decode(), set()).add(info.filename)
        for name in OLD_NAMES:
            for text in (data, data.lower()):
                if name.encode() in text or name.encode('utf-16-le') in text:
                    bad(f'старо име {name} в {info.filename}')
                    break
        for index, name in enumerate(private):
            if name.encode() in data or name.encode('utf-16-le') in data:
                secret.setdefault(index, set()).add(info.filename)
        if re.search(r'(^|/)(test|tests|testing|docs|\.git)/'
                     r'|\.(db|diary|xlsx|csv|map|symbols)$', info.filename):
            bad(f'излишен файл {info.filename}')
    for email, files in sorted(emails.items()):
        outside = sorted(f for f in files
                         if not re.search(r'NOTICES\.Z|/licenses/|LICENSE', f))
        if outside and email != 'diary@ahcbg.org':
            print(f'  прилича на имейл: {email} в {outside}')
    for path, files in sorted(homes.items())[:12]:
        bad(f'път {path[:110]} в {sorted(files)}')
    for index, files in secret.items():
        bad(f'лично име от списъка, ред {index + 1}, в {sorted(files)}')
    if not private:
        print('  лични имена: няма списък, не са търсени')


def signing_block(apk):
    """Списъкът на библиотеките, шифрован с ключ на Google, не бива да е вътре."""
    data = Path(apk).read_bytes()
    end = data.rfind(b'APK Sig Block 42')
    size, = struct.unpack_from('<Q', data, end - 8)
    at, blocks = end + 16 - size, set()
    while at < end - 8:
        length, kind = struct.unpack_from('<QI', data, at)
        blocks.add(kind)
        at += 8 + length
    if 0x504b4453 in blocks:
        bad('има шифрован списък на библиотеките (dependenciesInfo)')


def licenses(archive, gradle):
    print(' лицензи')
    raw = archive.read('assets/flutter_assets/NOTICES.Z')
    notices = zlib.decompress(raw, 31).decode()
    shown = {line.strip() for block in notices.split('-' * 80)
             for line in block.strip().split('\n\n')[0].splitlines()}
    graph = json.loads(Path('.dart_tool/package_graph.json').read_text())
    packages = {p['name']: p for p in graph['packages']}
    needed = set()
    queue = [d for root in graph['roots'] for d in packages[root]['dependencies']]
    while queue:
        name = queue.pop()
        if name not in needed:
            needed.add(name)
            queue += packages[name]['dependencies']
    # Пакетите от самия Flutter са под неговия лиценз.
    sdk = set(re.findall(r'^  (\S+):\n(?:    .*\n)*?    source: sdk',
                         Path('pubspec.lock').read_text(), re.M))
    missing = sorted(needed - shown - sdk)
    print(f'  Dart: {len(needed)} пакета, без бележка: {", ".join(missing) or "няма"}')
    for name in missing:
        bad(f'няма лиценз за пакета {name}')
    if not gradle:
        return
    libraries = sorted(set(re.findall(r'--- ([\w.-]+:[\w.-]+)', Path(gradle).read_text())))
    print(f'  Gradle: {len(libraries)} библиотеки от групите '
          + ', '.join(sorted({name.split(':')[0] for name in libraries})))
    for library in libraries:
        if not library.startswith(KNOWN_GRADLE):
            bad(f'библиотека извън екрана „Лицензи“: {library}')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--sdk', required=True)
    parser.add_argument('--ndk', required=True)
    parser.add_argument('--gradle', help='изходът на :app:dependencies')
    parser.add_argument('--mapping', help='mapping.txt от R8')
    parser.add_argument('apk', nargs='+')
    args = parser.parse_args()
    tools = max(Path(args.sdk, 'build-tools').iterdir(),
                key=lambda p: [int(n) for n in re.findall(r'\d+', p.name)])
    readelf = Path(args.sdk, 'ndk', args.ndk,
                   'toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-readelf')
    listed = Path('~/.config/diary-private.txt').expanduser()
    private = [line.strip() for line in listed.read_text().splitlines() if line.strip()] \
        if listed.exists() else []
    for apk in args.apk:
        print(f'\n{Path(apk).name}: {os.path.getsize(apk) / 1e6:.1f} MB')
        with zipfile.ZipFile(apk) as archive:
            manifest(tools / 'aapt2', apk)
            native(archive, apk, tools / 'zipalign', readelf)
            contents(archive, private, args.mapping)
            signing_block(apk)
            licenses(archive, args.gradle)
    print(f'\nПроблеми: {len(problems)}')
    sys.exit(1 if problems else 0)


main()
