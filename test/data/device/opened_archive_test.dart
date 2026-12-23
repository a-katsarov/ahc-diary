// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';
import 'dart:typed_data';

import 'package:ahc_diary/data/backup/archive_format.dart';
import 'package:ahc_diary/data/backup/backup_failure.dart';
import 'package:ahc_diary/data/backup/file_exchange.dart';
import 'package:ahc_diary/data/device/opened_archive.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../backup/backup_support.dart';

String _read(String path) => File(path).readAsStringSync();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory temporary;
  late Directory folder;
  Map<String, Object?>? answer;
  late DateTime now;
  ChannelArchiveArrivals arrivals() => ChannelArchiveArrivals(
    temporaryDirectory: () async => temporary,
    clock: () => now,
  );

  setUp(() {
    temporary = Directory.systemTemp.createTempSync('open_test');
    folder = Directory(
      p.join(temporary.path, ChannelArchiveArrivals.folderName),
    )..createSync();
    answer = null;
    // Часът на файловете е истинският.
    now = DateTime.now();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('org.ahcbg.diary/archive'),
          (call) async => answer,
        );
  });
  tearDown(() => temporary.deleteSync(recursive: true));

  File arrived([List<int> bytes = const [1]]) =>
      File(p.join(folder.path, 'случайно-име'))..writeAsBytesSync(bytes);

  group('името на чужд файл', () {
    test('е само за екрана: без път и без скрити знаци', () {
      for (final (given, shown) in [
        ('diary-backup-2026-12-22.diary', 'diary-backup-2026-12-22.diary'),
        ('../../databases/diary.db', 'diary.db'),
        ('/data/data/org.ahcbg.diary/files/diary/diary.db', 'diary.db'),
        (r'C:\Users\x\архив.diary', 'архив.diary'),
        ('..', 'backup.diary'),
        ('../', 'backup.diary'),
        ('  \n\t ', 'backup.diary'),
        // Знакът U+202E обръща текста и крие истинското разширение.
        ('снимка\u202Eyraid.exe', 'снимкаyraid.exe'),
        ('a\u0000b\u200Bc.diary', 'abc.diary'),
      ]) {
        expect(shownFileName(given), shown);
      }
      expect(shownFileName(null), 'backup.diary');
      expect(shownFileName('а' * 5000).runes.length, 60);
    });

    test('не определя кой файл се чете', () async {
      final file = arrived();
      final secret = File(p.join(temporary.path, 'diary.db'))
        ..writeAsStringSync('тайна');
      answer = {'path': file.path, 'name': '../diary.db'};
      final result = (await arrivals().take()).archive!;
      expect(result.file!.path, file.path);
      expect(result.name, 'diary.db');
      expect(secret.existsSync(), isTrue);
    });
  });

  test('приема се само файл направо в служебната папка', () async {
    final outside = File(p.join(temporary.path, 'друг'))..createSync();
    final nested = File(p.join(folder.path, 'вътре', 'файл'))
      ..createSync(recursive: true);
    for (final path in [
      outside.path,
      nested.path,
      p.join(folder.path, '..', 'друг'),
      '/etc/passwd',
      p.join(folder.path, 'няма-го'),
      42,
      null,
    ]) {
      answer = {'path': path, 'name': 'x.diary'};
      final result = (await arrivals().take()).archive!;
      expect(result.problem, ArrivalProblem.unreadable, reason: '$path');
      expect(result.file, isNull);
    }
    expect(outside.existsSync(), isTrue);
  });

  test('отказите от телефона и празното', () async {
    expect(await arrivals().take(), (archive: null, copying: false));
    answer = {'copying': true};
    expect(await arrivals().take(), (archive: null, copying: true));
    for (final problem in ArrivalProblem.values) {
      answer = {'problem': problem.name};
      expect((await arrivals().take()).archive!.problem, problem);
    }
    answer = {'problem': 'нещо ново'};
    expect(
      (await arrivals().take()).archive!.problem,
      ArrivalProblem.unreadable,
    );
  });

  test('чистенето пази само чакащия', () async {
    final keep = arrived();
    final old = File(p.join(folder.path, 'стар'))..createSync();
    await arrivals().clean(keep: keep);
    expect(keep.existsSync(), isTrue);
    expect(old.existsSync(), isFalse);
    await arrivals().clean();
    expect(folder.listSync(), isEmpty);
  });

  test('чистенето не пипа файла, който телефонът още копира', () async {
    final partial = File(p.join(folder.path, 'x$partialExtension'))
      ..writeAsBytesSync([1])
      // iOS пренася стария час на оригинала.
      ..setLastModifiedSync(DateTime(2020));
    await arrivals().clean();
    expect(partial.existsSync(), isTrue);
    now = now.add(const Duration(minutes: 11));
    await arrivals().clean();
    expect(partial.existsSync(), isFalse);
  });

  group('четенето на отворения файл', () {
    SystemFileExchange exchange() =>
        SystemFileExchange(temporaryDirectory: () async => temporary);

    Future<BackupProblem> problemOf(List<int> bytes) async {
      final file = arrived(bytes);
      try {
        await exchange().open(file, 'x.diary');
      } on BackupException catch (error) {
        expect(file.existsSync(), isFalse, reason: 'копието остава');
        return error.problem;
      }
      fail('Прието е');
    }

    test('чужд, празен, отрязан и от по-нова версия', () async {
      expect(await problemOf(const []), BackupProblem.notBackup);
      expect(await problemOf(List.filled(5000, 0x50)), BackupProblem.notBackup);
      expect(await problemOf(archiveMagic), BackupProblem.notBackup);
      final newer = Uint8List(200)..setAll(0, archiveMagic);
      ByteData.sublistView(newer).setUint16(8, 99, Endian.little);
      expect(await problemOf(newer), BackupProblem.newerVersion);
    });

    test(
      'огромен чужд файл се отказва, без да влиза целият в паметта',
      () async {
        final file = arrived(const []);
        // Дупка във файла: 3 GB без място на диска.
        final handle = file.openSync(mode: FileMode.write)
          ..truncateSync(3 * 1024 * 1024 * 1024)
          ..closeSync();
        expect(handle, isNotNull);
        await expectLater(
          exchange().open(file, 'x.diary'),
          throwsA(
            isA<BackupException>().having(
              (e) => e.problem,
              'problem',
              BackupProblem.tooLarge,
            ),
          ),
        );
        expect(file.existsSync(), isFalse);
      },
    );

    test('истински архив се чете и копието се трие', () async {
      final bytes = await sealArchive(
        const {'a': 1},
        testPassword,
        cost: cheapCost,
      );
      final file = arrived(bytes);
      final incoming = await exchange().open(file, 'архив.diary');
      expect(incoming.name, 'архив.diary');
      expect(incoming.bytes, bytes);
      expect(file.existsSync(), isFalse);
    });

    test('изчезнал файл', () async {
      final file = arrived()..deleteSync();
      await expectLater(
        exchange().open(file, 'x'),
        throwsA(
          isA<BackupException>().having(
            (e) => e.problem,
            'problem',
            BackupProblem.unreadable,
          ),
        ),
      );
    });
  });

  group('кодът на телефона', () {
    const android = 'android/app/src/main';
    final kotlin = [
      for (final name in ['ArchiveOpenPlugin', 'ArchiveCopy'])
        _read('$android/kotlin/org/ahcbg/diary/$name.kt'),
    ].join();
    final swift = _read('ios/Runner/SceneDelegate.swift');
    final manifest = _read('$android/AndroidManifest.xml');

    test('познава същото начало, папка, канал и откази', () {
      final magic = [
        for (final byte in archiveMagic)
          '0x${byte.toRadixString(16).padLeft(2, '0')}',
      ].join(', ');
      for (final code in [kotlin, swift]) {
        expect(code, contains(magic));
        expect(code, contains('"${ChannelArchiveArrivals.folderName}"'));
        expect(code, contains('org.ahcbg.diary/archive'));
        for (final problem in ArrivalProblem.values) {
          expect(code, contains('"${problem.name}"'));
        }
        expect(code, contains('"$partialExtension"'));
        expect(code, contains('"copying"'));
        expect(code, contains('"cancel"'));
        // Копието е със случайно име, а не с подаденото.
        expect(code, contains('UUID'));
      }
    });

    test('Android: само content://, без ново разрешение за файлове', () {
      final activity = RegExp(
        r'android:name="\.OpenArchiveActivity".*?</activity>',
        dotAll: true,
      ).firstMatch(manifest)![0]!;
      expect(activity, contains('android.intent.action.VIEW'));
      expect(activity, contains('application/octet-stream'));
      expect(activity, contains(r'.*\\.diary'));
      expect(
        RegExp('android:scheme="([^"]+)"')
            .allMatches(activity)
            .map((m) => m[1])
            .toSet(),
        {'content'},
      );
      expect(manifest, isNot(contains('EXTERNAL_STORAGE')));
      expect(manifest, isNot(contains('READ_MEDIA')));
      // Иначе адресът на файла стига до маршрутите и затваря отвореното.
      expect(
        manifest,
        matches(
          RegExp(r'flutter_deeplinking_enabled"\s+android:value="false"'),
        ),
      );
    });

    test('Android: адрес без право за четене не сваля приложението', () {
      final activity = _read(
        '$android/kotlin/org/ahcbg/diary/OpenArchiveActivity.kt',
      );
      expect(activity, contains('catch (_: SecurityException)'));
    });

    test('iOS: типът е обявен и файлът не се отваря на място', () {
      final plist = _read('ios/Runner/Info.plist');
      for (final key in [
        'UTExportedTypeDeclarations',
        'CFBundleDocumentTypes',
        '<string>diary</string>',
      ]) {
        expect(plist, contains(key));
      }
      for (final off in [
        'LSSupportsOpeningDocumentsInPlace',
        'FlutterDeepLinkingEnabled',
      ]) {
        expect(plist, matches(RegExp('<key>$off</key>\\s*<false/>')));
      }
    });
  });
}
