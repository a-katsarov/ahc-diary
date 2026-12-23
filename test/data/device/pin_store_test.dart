// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/device/pin_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'device_fakes.dart';

void main() {
  late MemorySecret secret;
  late DateTime now;
  PinStore store() => PinStore(secret, const QuickHasher(), () => now);

  setUp(() {
    secret = MemorySecret();
    now = DateTime.utc(2026, 12, 22, 12);
  });

  test('верен и грешен PIN', () async {
    expect(await store().exists(), isFalse);
    await store().save('123456');
    expect(await store().exists(), isTrue);
    expect(await store().check('654321'), isA<PinWrong>());
    expect(await store().check('123456'), isA<PinCorrect>());
  });

  test('паузите растат, пазят се след рестарт и нищо не се трие', () async {
    await store().save('123456');
    for (var i = 0; i < 4; i++) {
      expect(await store().check('000000'), isA<PinWrong>());
    }
    for (final pause in const [
      Duration(seconds: 30),
      Duration(minutes: 1),
      Duration(minutes: 5),
      Duration(minutes: 15),
      Duration(minutes: 15),
    ]) {
      final wait = await store().check('000000') as PinWait;
      expect(wait.until.difference(now), pause);
      // Нов обект, както след рестарт: и верният код чака.
      expect(await store().check('123456'), isA<PinWait>());
      expect(await store().waitUntil(), wait.until);
      now = wait.until;
    }
    expect(await store().waitUntil(), isNull);
    expect(await store().check('123456'), isA<PinCorrect>());
    // Броячът започва отначало.
    expect(await store().check('000000'), isA<PinWrong>());
  });

  test('върнат назад часовник не удължава паузата', () async {
    await store().save('123456');
    for (var i = 0; i < 5; i++) {
      await store().check('000000');
    }
    now = now.subtract(const Duration(days: 365));
    final until = (await store().waitUntil())!;
    expect(until.difference(now), const Duration(seconds: 30));
    now = until;
    expect(await store().check('123456'), isA<PinCorrect>());
  });

  group('с часовник от включването на телефона', () {
    late Duration running;
    PinStore steady() => PinStore(
      secret,
      const QuickHasher(),
      () => now,
      sinceBoot: () => running,
    );

    setUp(() async {
      running = const Duration(hours: 5);
      await steady().save('123456');
      for (var i = 0; i < 5; i++) {
        await steady().check('000000');
      }
    });

    test('преместен напред час не съкращава паузата', () async {
      now = now.add(const Duration(days: 1));
      expect(await steady().check('123456'), isA<PinWait>());
      running += const Duration(seconds: 30);
      expect(await steady().check('123456'), isA<PinCorrect>());
    });

    test('върнат назад час не я удължава', () async {
      now = now.subtract(const Duration(days: 1));
      running += const Duration(seconds: 31);
      expect(await steady().check('123456'), isA<PinCorrect>());
    });

    test('след рестарт важи часът на телефона', () async {
      running = const Duration(minutes: 1);
      expect(await steady().check('123456'), isA<PinWait>());
      now = now.add(const Duration(seconds: 31));
      expect(await steady().check('123456'), isA<PinCorrect>());
    });
  });

  test('истинският хеш е Argon2id, със сол и без самия PIN', () async {
    const hasher = SodiumPinHasher();
    final first = await hasher.hash('123456');
    final second = await hasher.hash('123456');
    expect(first, startsWith(r'$argon2id$'));
    expect(first, isNot(second));
    expect(first, isNot(contains('123456')));
    expect(await hasher.matches(first, '123456'), isTrue);
    expect(await hasher.matches(first, '123457'), isFalse);
  });
}
