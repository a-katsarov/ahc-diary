// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';

import 'package:ahc_diary/data/device/reminder_queue.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory folder;
  late ReminderQueue queue;
  final now = DateTime.utc(2026, 12, 22, 12);

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('queue');
    queue = ReminderQueue(folder);
  });
  tearDown(() => folder.delete(recursive: true));

  File lock() => File('${folder.path}/lock');

  test('двама не пренареждат едновременно', () async {
    var inside = 0, most = 0;
    Future<void> work() async {
      inside++;
      most = inside > most ? inside : most;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      inside--;
    }

    await Future.wait([
      for (var i = 0; i < 4; i++)
        // Отделна опашка, както от друг изолат.
        ReminderQueue(folder).exclusively(() => now, work),
    ]);
    expect(most, 1);
    expect(lock().existsSync(), isFalse);
  });

  test('грешка вътре отключва', () async {
    await expectLater(
      queue.exclusively<void>(() => now, () => throw StateError('x')),
      throwsStateError,
    );
    expect(await queue.exclusively(() => now, () async => 1), 1);
  });

  test('ключалка от спрян процес или стара не спира', () async {
    for (final content in [
      '-1 x ${now.millisecondsSinceEpoch}',
      '$pid x ${now.subtract(const Duration(minutes: 1)).millisecondsSinceEpoch}',
      'развалена ключалка',
    ]) {
      lock().writeAsStringSync(content);
      expect(await queue.exclusively(() => now, () async => content), content);
    }
  });

  test('папка, която не приема файлове: работи се без ключалка', () async {
    // На мястото на папката има файл, както при препълнен или счупен диск.
    final blocked = File('${folder.path}/blocked')..createSync();
    final clock = Stopwatch()..start();
    expect(
      await ReminderQueue(Directory(blocked.path))
          .exclusively(() => now, () async => 'готово'),
      'готово',
    );
    expect(clock.elapsed, lessThan(const Duration(seconds: 2)));
  });

  test('ключалка, отключена между проверките, не се прескача', () async {
    var inside = 0;
    await Future.wait([
      for (var i = 0; i < 8; i++)
        ReminderQueue(folder).exclusively(DateTime.now, () async {
          expect(++inside, 1);
          await Future<void>.delayed(const Duration(milliseconds: 5));
          inside--;
        }),
    ]);
  });

  test('замразен изпълнител: другият я взима, старият се отказва', () async {
    var clock = now;
    final old = ReminderQueue(folder);
    final young = ReminderQueue(folder);
    final frozen = Completer<void>();
    final started = Completer<void>();
    var scheduled = 0;
    final first = old.exclusively(() => clock, () async {
      old.ensureMine();
      scheduled++;
      started.complete();
      await frozen.future;
      old.ensureMine();
      scheduled++;
    });
    await started.future;
    clock = clock.add(const Duration(seconds: 21));
    await young.exclusively(() => clock, () async {
      young.ensureMine();
      // Старият се събужда, докато новият още работи.
      frozen.complete();
      await expectLater(first, throwsA(isA<LockLost>()));
      expect(scheduled, 1);
      // Чуждата ключалка не е изтрита.
      expect(lock().existsSync(), isTrue);
      young.ensureMine();
    });
    expect(folder.listSync(), isEmpty);
  });

  test('който работи дълго, не губи ключалката', () async {
    var clock = now;
    final other = ReminderQueue(folder);
    final order = <String>[];
    late Future<void> waiting;
    await queue.exclusively(() => clock, () async {
      waiting = other.exclusively(() => clock, () async => order.add('друг'));
      for (var second = 0; second < 60; second += 3) {
        clock = clock.add(const Duration(seconds: 3));
        queue.ensureMine();
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      order.add('дълъг');
    });
    await waiting;
    expect(order, ['дълъг', 'друг']);
  });

  test('казаното за пропуснати се помни, развален файл не пречи', () {
    expect(queue.readMissed(), isEmpty);
    queue.writeMissed({'a': now});
    expect(queue.readMissed(), {'a': now});
    File('${folder.path}/missed.txt').writeAsStringSync('{');
    expect(queue.readMissed(), isEmpty);
  });
}
