// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' show Random;
import 'dart:typed_data';

import 'package:ahc_diary/data/backup/archive_format.dart';
import 'package:ahc_diary/data/backup/backup_failure.dart';
import 'package:ahc_diary/data/backup/backup_service.dart';
import 'package:ahc_diary/data/backup/diary_rows.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sodium/sodium_sumo.dart';

import 'backup_support.dart';

// Тук работи истинската libsodium, а не заместител.

final _random = Random(1);

void main() {
  /// Голямо и несвиваемо, за да има няколко парчета.
  Map<String, Object?> payload() => {
    'text': base64Encode([
      for (var i = 0; i < 150000; i++) _random.nextInt(256),
    ]),
    'кирилица': 'ъгъл',
  };

  Future<Uint8List> seal(Object payload, [String password = testPassword]) =>
      sealArchive(payload, password, cost: cheapCost);

  test('архивът се отваря със същата парола и е различен всеки път', () async {
    final data = payload();
    final first = await seal(data);
    final second = await seal(data);
    expect(await openArchive(first, testPassword), data);
    expect(await openArchive(second, testPassword), data);
    expect(first.sublist(23, 39), isNot(second.sublist(23, 39)), reason: 'сол');
    expect(first.sublist(40, 64), isNot(second.sublist(40, 64)));
    expect(latin1.decode(first), isNot(contains('text')));
  });

  test('заглавната част е точно по формата', () async {
    final file = await sealArchive(const {'a': 1}, testPassword);
    expect(latin1.decode(file.sublist(0, 8)), 'DIARYBK\u0000');
    final data = ByteData.sublistView(file);
    expect(data.getUint16(8, Endian.little), 1);
    expect(data.getUint8(10), 1, reason: 'Argon2id');
    expect(data.getUint32(11, Endian.little), 3);
    expect(data.getUint64(15, Endian.little), 64 * 1024 * 1024);
    expect(data.getUint8(39), 1, reason: 'secretstream');
    expect(await openArchive(file, testPassword), {'a': 1});
  });

  test('ключът е точно Argon2id на libsodium с NFC паролата', () async {
    // Независимо отваряне само с функциите на пакета.
    final file = await seal(const {'a': 1}, 'й-парола-за-проверка');
    final sodium = await SodiumSumoInit.init();
    final key = sodium.crypto.pwhash.callRaw(
      outLen: 32,
      password: Int8List.fromList(utf8.encode('\u0439-парола-за-проверка')),
      salt: file.sublist(23, 39),
      opsLimit: cheapCost.operations,
      memLimit: cheapCost.memory,
      alg: CryptoPwhashAlgorithm.argon2id13,
    );
    final opened = await sodium.crypto.secretStream
        .pullEx(
          cipherStream: Stream.fromIterable([
            SecretStreamCipherMessage(file.sublist(40, 64)),
            SecretStreamCipherMessage(
              file.sublist(64),
              additionalData: file.sublist(0, 40),
            ),
          ]),
          key: key,
        )
        .single;
    expect(opened.tag, SecretStreamMessageTag.finalPush);
    expect(jsonDecode(utf8.decode(gzip.decode(opened.message))), {'a': 1});
  });

  test('паролата съвпада и когато „й“ идва от друг телефон', () async {
    final file = await seal(const {'a': 1}, 'чай-\u0439-облак-мост');
    expect(await openArchive(file, ' чай-\u0438\u0306-облак-мост '), {'a': 1});
  });

  test('главни букви, интервали и дълги тирета не пречат', () async {
    final file = await seal(const {'a': 1}, 'облак-мост-круша');
    for (final typed in [
      'Облак-мост-круша',
      'облак мост  круша',
      'облак – мост—круша',
      'ОБЛАК_МОСТ_КРУША',
    ]) {
      expect(await openArchive(file, typed), {'a': 1}, reason: typed);
    }
    // Собствена парола с интервали и главни букви се отваря, както е.
    final own = await seal(const {'a': 1}, 'Моята Парола 2026');
    expect(await openArchive(own, 'Моята Парола 2026'), {'a': 1});
    await expectLater(
      openArchive(own, 'моята парола 2025'),
      failsWith(BackupProblem.cannotOpen),
    );
  });

  test('грешна парола', () async {
    final file = await seal(payload());
    for (final wrong in ['', 'друга парола', '$testPassword.', 'Облак']) {
      await expectLater(
        openArchive(file, wrong),
        failsWith(BackupProblem.cannotOpen),
      );
    }
  });

  test('променен байт в коя да е част не минава', () async {
    final file = await seal(payload());
    const chunk = 64 * 1024 + 17;
    final places = [
      for (var i = 0; i < 64; i++) i,
      64,
      64 + 100,
      64 + chunk - 1,
      64 + chunk,
      64 + chunk + 500,
      64 + 2 * chunk - 1,
      file.length - 17,
      file.length - 1,
    ];
    for (final place in places) {
      // Най-младшият бит на memlimit и opslimit остава в границите.
      final changed = Uint8List.fromList(file)..[place] ^= 1;
      await expectLater(
        openArchive(changed, testPassword),
        throwsA(isA<BackupException>()),
        reason: 'байт $place',
      );
    }
  });

  test('отрязан, удължен и разместен файл не минава', () async {
    final file = await seal(payload());
    const chunk = 64 * 1024 + 17;
    expect(file.length, greaterThan(64 + 2 * chunk));
    for (final length in [
      64,
      64 + 10,
      64 + 17,
      64 + chunk,
      64 + 2 * chunk,
      file.length - 1,
    ]) {
      await expectLater(
        openArchive(Uint8List.sublistView(file, 0, length), testPassword),
        failsWith(BackupProblem.cannotOpen),
        reason: 'до $length',
      );
    }
    final swapped = Uint8List.fromList([
      ...file.sublist(0, 64),
      ...file.sublist(64 + chunk, 64 + 2 * chunk),
      ...file.sublist(64, 64 + chunk),
      ...file.sublist(64 + 2 * chunk),
    ]);
    for (final other in [
      swapped,
      Uint8List.fromList([...file, 0]),
      Uint8List.fromList([...file, ...file.sublist(64)]),
    ]) {
      await expectLater(
        openArchive(other, testPassword),
        failsWith(BackupProblem.cannotOpen),
      );
    }
  });

  test('чужд файл и по-нова версия се разпознават без парола', () async {
    for (final bytes in [
      <int>[],
      utf8.encode('PK\u0003\u0004 не е архив'),
      List.filled(500, 0),
    ]) {
      await expectLater(
        openArchive(Uint8List.fromList(bytes), testPassword),
        failsWith(BackupProblem.notBackup),
      );
    }
    final newer = await seal(const {'a': 1})
      ..[8] = 2;
    await expectLater(
      openArchive(newer, testPassword),
      failsWith(BackupProblem.newerVersion),
    );
  });

  test('злонамерени параметри се отказват преди смятането', () async {
    final file = await seal(const {'a': 1});
    void expectRefused(void Function(ByteData data) change) {
      final changed = Uint8List.fromList(file);
      change(ByteData.sublistView(changed));
      // `parse` не смята нищо: отказът идва преди Argon2id.
      expect(
        () => ArchiveHeader.parse(changed),
        failsWith(BackupProblem.cannotOpen),
      );
    }

    expectRefused((d) => d.setUint64(15, 1 << 40, Endian.little));
    expectRefused((d) => d.setUint64(15, -1, Endian.little));
    expectRefused((d) => d.setUint64(15, maxKdfMemory + 1024, Endian.little));
    expectRefused((d) => d.setUint64(15, 1024, Endian.little));
    expectRefused((d) => d.setUint32(11, 0, Endian.little));
    expectRefused((d) => d.setUint32(11, 0xffffffff, Endian.little));
    expectRefused((d) => d.setUint8(10, 9));
    expectRefused((d) => d.setUint8(39, 9));
    expectRefused((d) => d.setUint16(8, 0, Endian.little));
  });

  test('файл и съдържание над границата се отказват', () async {
    await expectLater(
      openArchive(Uint8List(maxArchiveBytes + 1), testPassword),
      failsWith(BackupProblem.tooLarge),
    );
    // Малък файл, който се разгъва над границата.
    final bomb = await _sealRaw(maxPayloadBytes + 1);
    expect(bomb.length, lessThan(1024 * 1024));
    await expectLater(
      openArchive(bomb, testPassword),
      failsWith(BackupProblem.tooLarge),
    );
  });

  test('копието за отмяна се отваря само с ключа на базата', () async {
    final keys = MemoryKeyStore(), other = MemoryKeyStore();
    final sealed = await sealLocal(const {'a': 1}, keys.key!);
    expect(await openLocal(sealed, keys.key!), {'a': 1});
    await expectLater(
      openLocal(sealed, other.key!),
      failsWith(BackupProblem.cannotOpen),
    );
    sealed[30] ^= 1;
    await expectLater(
      openLocal(sealed, keys.key!),
      failsWith(BackupProblem.cannotOpen),
    );
  });

  test('всяка таблица и колона от базата е в архива', () async {
    final phone = Phone('мама');
    await phone.fill();
    final payload =
        (await openArchive(await phone.export(), testPassword))! as Map;
    final tables = payload['tables'] as Map;
    final existing = await phone.db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    expect(
      tables.keys.toSet(),
      {for (final row in existing) row.data['name']}
        // Белезите са отделно в архива: не са записи на дете.
        ..remove(deletedChildrenTable)
        // Само за този телефон.
        ..remove('local_values'),
      reason: 'нова таблица се добавя в backupTables',
    );
    for (final MapEntry(key: name, value: table) in tables.entries) {
      final columns = await phone.db
          .customSelect('PRAGMA table_info($name)')
          .get();
      expect(((table as Map)['columns'] as List).toSet(), {
        for (final row in columns) row.data['name'],
      }, reason: '$name');
      expect(table['rows'], isNotEmpty, reason: 'fill() няма запис в $name');
    }
  });

  test('целият път с истинските параметри в отделен isolate', () async {
    final phone = Phone('мама');
    await phone.fill();
    final service = BackupService(
      db: phone.db,
      settings: phone.settings,
      deviceId: phone.deviceId,
      clock: Phone.tick,
      undo: phone.undo,
      run: <T>(work) => Isolate.run(work),
    );
    final watch = Stopwatch()..start();
    final file = await service.create(password: testPassword);
    printOnFailure('създаване: ${watch.elapsed}');
    final content = await service.open(file, testPassword);
    expect(content.rows, await phone.rows());
    for (final table in backupTables) {
      expect(content.rows[table], isNotEmpty, reason: table);
    }
  });
}

/// Архив с правилна парола, чието съдържание е [length] интервала.
Future<Uint8List> _sealRaw(int length) async {
  final sodium = await SodiumSumoInit.init();
  final packed = BytesBuilder();
  final sink = gzip.encoder.startChunkedConversion(
    ByteConversionSink.withCallback(packed.add),
  );
  final part = Uint8List(1024 * 1024)..fillRange(0, 1024 * 1024, 0x20);
  for (var left = length; left > 0; left -= part.length) {
    sink.add(left < part.length ? part.sublist(0, left) : part);
  }
  sink.close();
  final plain = packed.takeBytes();
  final salt = sodium.randombytes.buf(16);
  final key = sodium.crypto.pwhash.callRaw(
    outLen: 32,
    password: Int8List.fromList(utf8.encode(testPassword)),
    salt: salt,
    opsLimit: cheapCost.operations,
    memLimit: cheapCost.memory,
    alg: CryptoPwhashAlgorithm.argon2id13,
  );
  // Свитото е под едно парче само при малки размери, затова се дели.
  const chunk = 64 * 1024;
  final header = ArchiveHeader(cost: cheapCost, salt: salt).toBytes();
  final result = BytesBuilder()..add(header);
  Stream<SecretStreamPlainMessage> messages() async* {
    for (var start = 0; start < plain.length; start += chunk) {
      final last = start + chunk >= plain.length;
      yield SecretStreamPlainMessage(
        plain.sublist(start, last ? plain.length : start + chunk),
        additionalData: start == 0 ? header : null,
        tag: last
            ? SecretStreamMessageTag.finalPush
            : SecretStreamMessageTag.message,
      );
    }
  }

  await for (final event in sodium.crypto.secretStream.pushEx(
    messageStream: messages(),
    key: key,
  )) {
    result.add(event.message);
  }
  return result.takeBytes();
}
