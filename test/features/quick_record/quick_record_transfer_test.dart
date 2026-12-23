// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';
import 'dart:io';

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/device/quick_record_queue.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/rules/episode_end.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/children/child_deletion.dart';
import 'package:ahc_diary/features/episode/episode_actions.dart';
import 'package:ahc_diary/features/quick_record/quick_record_controller.dart';
import 'package:ahc_diary/features/quick_record/quick_record_transfer.dart';
import 'package:ahc_diary/features/video/video_cleanup.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../support/pump_app.dart';
import 'support.dart';

void main() {
  late FakeQuickRecordDevice device;
  late AppDatabase database;
  late SettingsStore settings;
  late QuickRun app;
  late String child;

  QuickRun run({DateTime? now}) =>
      QuickRun(device, database, settings, now: now);

  setUp(() async {
    device = fakeDevice();
    database = memoryDatabase();
    addTearDown(database.close);
    settings = SettingsStore.inMemory();
    app = run();
    child = await app.addChild('Първо');
  });

  final tapped = testNow.subtract(const Duration(minutes: 2));

  test('спряно приложение: докосването става отворен пристъп', () async {
    final id = device.tap(child, tapped);
    await app.controller.start();

    final episode = (await app.episodes(child)).single;
    expect(episode.id, id);
    expect(episode.startedAt, tapped);
    expect(episode.startedAtOffset, 120);
    expect(episode.startPrecision, StartPrecision.seen);
    expect(episode.type, EpisodeType.unknown);
    expect(episode.isOpen, isTrue);
    expect(device.files, isEmpty);
    expect(device.refreshes, greaterThan(0));
  });

  test('рестарт: опашката чака следващото пускане и влиза веднъж', () async {
    await app.controller.start();
    app.container.dispose();
    device.tap(child, tapped);
    final second = run();
    await second.controller.start();
    await second.controller.sync();
    second.container.dispose();
    final third = run();
    await third.controller.start();
    expect(await third.episodes(child), hasLength(1));
  });

  test('спиране след записа, преди изчистването: без втори пристъп', () async {
    final id = device.tap(child, tapped);
    final saved = device.file('$id.start').readAsStringSync();
    await app.controller.start();
    await app.container
        .read(episodeActionsProvider)
        .setEnd(id, Moment(testNow, 120));
    // Файлът е останал, а пристъпът междувременно е приключен.
    device.file('$id.start').writeAsStringSync(saved);
    await run().controller.start();
    expect(await app.episodes(child), hasLength(1));
    expect(device.files, isEmpty);
  });

  test('спиране преди записа в базата: файлът остава и се повтаря', () async {
    final id = device.tap(child, tapped);
    await database.customStatement(
      'CREATE TRIGGER stop BEFORE INSERT ON episodes '
      "BEGIN SELECT RAISE(ABORT, 'stop'); END",
    );
    await app.controller.start();
    expect(await app.episodes(child), isEmpty);
    expect(device.files, {'$id.start'});

    await database.customStatement('DROP TRIGGER stop');
    await run().controller.start();
    expect((await app.episodes(child)).single.id, id);
    expect(device.files, isEmpty);
  });

  test(
    'спиране преди състоянието: файлът остава, повторът не удвоява',
    () async {
      final id = device.tap(child, tapped);
      // Папка на мястото на файла: състоянието не може да се запише.
      final blocker = Directory('${device.folder.path}/state.json')
        ..createSync();
      File('${blocker.path}/x').createSync();
      await app.controller.start();
      expect(await app.episodes(child), hasLength(1));
      expect(device.file('$id.start').existsSync(), isTrue);

      blocker.deleteSync(recursive: true);
      await run().controller.start();
      expect(await app.episodes(child), hasLength(1));
      expect(device.file('$id.start').existsSync(), isFalse);
    },
  );

  test('двойно докосване: един пристъп', () async {
    device
      ..tap(child, tapped)
      ..tap(child, tapped.add(const Duration(milliseconds: 300)), tail: 2);
    await app.controller.start();
    expect((await app.episodes(child)).single.startedAt, tapped);
    expect(device.files, isEmpty);
  });

  test('две прехвърляния наведнъж: един пристъп', () async {
    await app.controller.start();
    device.tap(child, tapped);
    await Future.wait([app.controller.sync(), app.controller.sync()]);
    expect(await app.episodes(child), hasLength(1));
  });

  test('вече тече пристъп: остава той', () async {
    final actions = app.container.read(episodeActionsProvider);
    final open = await actions.start(
      child,
      Moment(testNow.subtract(const Duration(minutes: 9)), 120),
    );
    device.tap(child, tapped);
    await app.controller.start();
    expect((await app.episodes(child)).single.id, open);
  });

  test(
    'докоснато малко преди пристъпа в приложението: мести началото',
    () async {
      final actions = app.container.read(episodeActionsProvider);
      final open = await actions.start(child, Moment(testNow, 120));
      device.tap(child, tapped);
      await app.controller.start();
      final episode = (await app.episodes(child)).single;
      expect(episode.id, open);
      expect(episode.startedAt, tapped);
    },
  );

  test('приключил пристъп не поглъща новото докосване', () async {
    final actions = app.container.read(episodeActionsProvider);
    await actions.start(
      child,
      Moment(testNow.subtract(const Duration(hours: 3)), 120),
      end: Moment(testNow.subtract(const Duration(hours: 2)), 120),
    );
    device.tap(child, tapped);
    await app.controller.start();
    expect(await app.episodes(child), hasLength(2));
  });

  test('отмяна преди прехвърляне: пита дали да се върне', () async {
    device.cancel(device.tap(child, tapped));
    await app.controller.start();
    expect(await app.episodes(child), isEmpty);
    expect(app.kinds, [QuickQuestionKind.cancelled]);
    expect(app.waiting.single.action.at!.utc, tapped);

    // И след рестарт още пита, а върнатото влиза с часа си.
    final again = run();
    await again.controller.start();
    await again.controller.restore(again.waiting.single);
    expect((await again.episodes(child)).single.startedAt, tapped);
    expect(again.waiting, isEmpty);
    expect(device.files, isEmpty);
  });

  test('отмяна след прехвърляне: маха се и пита дали да се върне', () async {
    final id = device.tap(child, tapped);
    await app.controller.start();
    expect(
      ((device.state['open']! as Map)[child] as Map)['undoUntil'],
      tapped.add(const Duration(minutes: 5)).millisecondsSinceEpoch,
    );
    device.cancel(id);
    await app.controller.sync();
    expect(await app.episodes(child), isEmpty);
    expect(device.state['open'], isEmpty);
    expect(app.kinds, [QuickQuestionKind.cancelled]);
    expect(app.waiting.single.childId, child);

    await app.controller.restore(app.waiting.single);
    expect((await app.episodes(child)).single.id, id);
    expect(app.waiting, isEmpty);
    expect(device.files, isEmpty);
  });

  test('отказано връщане: не пита пак', () async {
    device.cancel(device.tap(child, tapped));
    await app.controller.start();
    await app.controller.discard(app.waiting.single);
    expect(app.waiting, isEmpty);
    expect(device.files, isEmpty);
    expect(await app.episodes(child), isEmpty);
  });

  test('изтрит в приложението пристъп не се предлага за връщане', () async {
    final id = device.tap(child, tapped);
    await app.controller.start();
    await app.container.read(episodesRepositoryProvider).remove(id);
    device.cancel(id);
    await app.controller.sync();
    expect(app.waiting, isEmpty);
    expect(device.files, isEmpty);
  });

  test('отмяна, прекъсната между двата файла: не се връща', () async {
    final id = device.tap(child, tapped);
    final saved = device.file('$id.start').readAsStringSync();
    await app.controller.start();
    device
      ..cancel(id)
      ..file('$id.start').writeAsStringSync(saved);
    await app.controller.sync();
    // Остава само старото начало, вече без отмяната.
    device.file('$id.start').writeAsStringSync(saved);
    await run().controller.start();
    expect(await app.episodes(child), isEmpty);
  });

  test('отмяна между четенето и триенето: не се губи', () async {
    final id = device.tap(child, tapped);
    final queue = _LateCancel(device);
    final transfer = app.container.read(
      Provider((ref) => QuickRecordTransfer(ref, queue)),
    );
    await transfer.run();
    // Пристъпът вече е в базата, а отмяната чака.
    expect(await app.episodes(child), hasLength(1));
    expect(device.files, {'$id.cancel'});

    final result = await transfer.run();
    expect(await app.episodes(child), isEmpty);
    expect(result.questions.single.kind, QuickQuestionKind.cancelled);
  });

  test('допълнен пристъп не се трие с отмяна', () async {
    final id = device.tap(child, tapped);
    await app.controller.start();
    await app.container
        .read(episodeActionsProvider)
        .chooseType(id, EpisodeType.dystonia);
    device.cancel(id);
    await app.controller.sync();
    expect((await app.episodes(child)).single.type, EpisodeType.dystonia);
    final open = (device.state['open']! as Map)[child] as Map;
    expect(open.containsKey('undoUntil'), isFalse);
  });

  test('развален файл не спира другите и се дава на родителя', () async {
    final broken = actionId(tapped, 7);
    device.file('$broken.start').writeAsStringSync('{"id": "');
    device.file('нещо.start').writeAsStringSync('');
    device.file('$broken.start.tmp').writeAsStringSync('{');
    final good = device.tap(child, tapped);
    await app.controller.start();
    expect((await app.episodes(child)).single.id, good);
    expect(app.waiting.map((q) => q.action.at?.utc), [tapped, null]);
    expect(app.kinds, [
      QuickQuestionKind.damaged,
      QuickQuestionKind.unreadable,
    ]);

    await app.controller.discard(app.waiting.last);
    expect(app.waiting.single.action.id, broken);
  });

  test('развален файл се записва с часа от номера си', () async {
    final broken = actionId(tapped, 7);
    device.file('$broken.start').writeAsStringSync('');
    await app.controller.start();
    await app.controller.assign(app.waiting.single, child);
    final episode = (await app.episodes(child)).single;
    expect((episode.id, episode.startedAt), (broken, tapped));
    expect(app.waiting, isEmpty);
    expect(device.files, isEmpty);
  });

  test('изтрито дете: чака избор, после влиза при другото', () async {
    final other = await app.addChild('Второ');
    await app.container.read(childrenRepositoryProvider).remove(child);
    device.tap(child, tapped);
    await app.controller.start();
    expect(app.waiting, hasLength(1));
    expect(device.files, hasLength(1));

    // И след рестарт още чака.
    final again = run();
    await again.controller.start();
    await again.controller.assign(again.waiting.single, other);
    expect((await app.episodes(other)).single.startedAt, tapped);
    expect(again.waiting, isEmpty);
    expect(device.files, isEmpty);
  });

  test('празен дневник: докосването чака', () async {
    await app.container.read(childrenRepositoryProvider).remove(child);
    device.tap(child, tapped);
    await app.controller.start();
    expect(app.waiting, hasLength(1));
    expect(device.state['children'], isEmpty);
    expect(device.state.containsKey('buttonChild'), isFalse);
  });

  group('окончателно изтрито дете', () {
    late String other;

    setUp(() async {
      other = await app.addChild('Второ');
      await app.controller.start();
      await app.controller.setShowNames(true);
    });

    // Само моето чистене: другите имат нужда от своите папки.
    Future<void> delete(String id) async {
      await app.container.read(childrenRepositoryProvider).deleteForever(id);
      await app.container.read(quickRecordCleanupProvider)(id);
    }

    test('чакащото му, името и номерът му изчезват', () async {
      device.tap(child, tapped);
      await app.controller.sync();
      final local = app.container.read(localValuesProvider);
      Future<List<Object?>?> recent() => local.get('quickRecord.recent');
      expect(await recent(), hasLength(1));
      // В нешифрования файл номерата биха издали кога е бил пристъпът.
      expect(settings.get<Object>('quickRecord.recent'), isNull);
      final cancelled = device.tap(child, tapped, tail: 2);
      device
        ..cancel(cancelled)
        ..file('${actionId(tapped, 3)}.start').writeAsStringSync('{"$child')
        ..file('${actionId(tapped, 4)}.start.tmp').writeAsStringSync(child);
      // Всеки списък пази и номер на другото дете.
      final future = testNow.add(const Duration(days: 1));
      final ofOther = device.tap(other, future, tail: 6);
      final lists = ['future', 'accepted', 'restoring'];
      for (final list in lists) {
        await local.set('quickRecord.$list', [cancelled, ofOther]);
      }
      final kept = device.tap(other, tapped, tail: 5);

      await delete(child);
      expect(device.files, {'$ofOther.start'});
      for (final file in device.folder.listSync().whereType<File>()) {
        expect(file.readAsStringSync(), isNot(contains(child)));
        expect(file.readAsStringSync(), isNot(contains('Първо')));
      }
      expect(device.state['buttonChild'], other);
      // Докосването на другото дете е останало негово.
      expect((await app.episodes(other)).single.id, kept);
      expect((await recent())!.first, kept);
      for (final list in ['recent', 'cancelled', ...lists]) {
        final ids = await local.get<List<Object?>>('quickRecord.$list');
        expect(ids ?? const [], isNot(contains(cancelled)), reason: list);
        if (lists.contains(list)) expect(ids, [ofOther], reason: list);
      }
      expect(app.waiting.single.action.id, ofOther);
    });

    test('докосване от стар widget пита и не отива при другото', () async {
      await delete(child);
      device.tap(child, tapped);
      await app.controller.sync();
      expect(app.waiting, hasLength(1));
      expect(await app.episodes(other), isEmpty);
    });

    test('чистенето чака старта и казва, когато не е станало', () async {
      device.tap(child, tapped);
      // Още не е пускано: чистенето само го започва и го изчаква.
      final app = run();
      expect(app.status.available, isFalse);
      await app.controller.childDeleted('няма-такова-дете');
      expect(app.status.available, isTrue);

      // Има какво да се чисти, но базата отказва.
      final local = app.container.read(localValuesProvider);
      await local.set('quickRecord.future', ['стар номер']);
      await database.customStatement(
        'CREATE TRIGGER refuse BEFORE DELETE ON local_values '
        "BEGIN SELECT RAISE(ABORT, 'refused'); END",
      );
      await database.customStatement(
        'CREATE TRIGGER refuse2 BEFORE UPDATE ON local_values '
        "BEGIN SELECT RAISE(ABORT, 'refused'); END",
      );
      await expectLater(app.controller.childDeleted(child), throwsA(anything));
      await database.customStatement('DROP TRIGGER refuse');
      await database.customStatement('DROP TRIGGER refuse2');
      // Опашката не е спряла.
      await app.controller.childDeleted(child);
      expect(await local.get<Object>('quickRecord.future'), isNull);
    });

    test('чистенето е закачено към изтриването', () async {
      final cleaned = <String>[];
      final container = ProviderContainer(
        overrides: [
          videoCleanupProvider.overrideWithValue((_) async {}),
          quickRecordCleanupProvider.overrideWithValue(
            (id) async => cleaned.add(id),
          ),
        ],
      );
      addTearDown(container.dispose);
      for (final hook in container.read(childDeletedHooksProvider).values) {
        try {
          await hook((childId: child, attachmentFiles: const []));
        } on Object {
          // Чистенията на другите тук са без своите папки.
        }
      }
      expect(cleaned, [child]);
    });
  });

  test('внесен пациент няма бърз запис', () async {
    final patient = await app.addChild('Пациент');
    await database.customStatement(
      'UPDATE children SET origin = ? WHERE id = ?',
      [ChildOrigin.patient.name, patient],
    );
    device.tap(patient, tapped);
    await app.controller.start();
    expect(
      [
        for (final c in (device.state['children']! as List).cast<Map>())
          c['id'],
      ],
      [child],
    );
    expect(app.waiting, hasLength(1));
    expect(await database.select(database.episodes).get(), isEmpty);
  });

  test('смяна на часовата зона: пази се часът на докосването', () async {
    device.tap(child, tapped, offset: 60);
    await app.controller.start();
    final episode = (await app.episodes(child)).single;
    expect(episode.startedAt, tapped);
    expect(episode.start.time.toString(), '13:18');
  });

  test('докосвания на две деца не си пречат', () async {
    final other = await app.addChild('Второ');
    device
      ..tap(child, tapped)
      ..tap(other, tapped, tail: 2);
    await app.controller.start();
    expect(await app.episodes(child), hasLength(1));
    expect(await app.episodes(other), hasLength(1));
  });

  test('състоянието е без име, вид и бройки, докато не се разреши', () async {
    await app.addChild('Второ');
    device.tap(child, tapped);
    await app.controller.start();
    final text = device.file(QuickRecordQueue.stateFile).readAsStringSync();
    expect(text, isNot(contains('Първо')));
    expect(text, isNot(contains('unknown')));
    final children = (device.state['children']! as List).cast<Map>();
    expect(children.first.keys, {'id', 'number', 'color'});
    expect([for (final c in children) c['number']], [1, 2]);

    await app.controller.setShowNames(true);
    expect(
      [
        for (final c in (device.state['children']! as List).cast<Map>())
          c['name'],
      ],
      ['Първо', 'Второ'],
    );
  });

  test('езикът и темата стигат до widget-а', () async {
    await app.controller.start();
    // Без избор widget-ът сам следва телефона.
    expect(device.state.keys, isNot(contains('language')));
    final notifier = app.container.read(settingsProvider.notifier);
    await notifier.setLanguage(AppLanguage.bulgarian);
    await notifier.setTheme(ThemeChoice.dark);
    await app.controller.sync();
    expect(device.state['language'], 'bg');
    expect(device.state['theme'], 'dark');
  });

  test(
    'бутонът е за своето дете и изборът на друг екран не го мести',
    () async {
      final other = await app.addChild('Второ');
      await app.controller.start();
      expect(device.state['buttonChild'], child);
      // Така го сменят напомнянията и изборът в „Днес“.
      await app.container.read(settingsProvider.notifier).setActiveChild(other);
      await app.controller.sync();
      expect(device.state['buttonChild'], child);

      await app.controller.setButtonChild(other);
      expect(device.state['buttonChild'], other);
      expect(app.status.buttonChild, other);
    },
  );

  test('изтрито дете на бутона: при две останали се чака избор', () async {
    final second = await app.addChild('Второ');
    final third = await app.addChild('Трето');
    await app.controller.start();
    Future<void> delete(String id) async {
      await app.container.read(childrenRepositoryProvider).deleteForever(id);
      await app.container.read(quickRecordCleanupProvider)(id);
    }

    await delete(child);
    expect(device.state.containsKey('buttonChild'), isFalse);
    expect(app.status.buttonChild, isNull);
    // „Дете 2“ и „Дете 3“ пазят номерата си.
    expect(app.status.numbers, {second: 2, third: 3});
    final added = await app.addChild('Четвърто');
    await app.controller.sync();
    expect(app.status.numbers[added], 4);

    await delete(second);
    await delete(added);
    expect(device.state['buttonChild'], third);
  });

  test('името изчезва, когато остане едно дете', () async {
    final other = await app.addChild('Второ');
    await app.controller.start();
    await app.controller.setShowNames(true);
    String text() => device.file(QuickRecordQueue.stateFile).readAsStringSync();
    expect(text(), contains('Първо'));
    await app.container.read(childrenRepositoryProvider).deleteForever(other);
    await app.container.read(quickRecordCleanupProvider)(other);
    expect(text(), isNot(contains('Първо')));
  });

  group('докосване до друг пристъп', () {
    Future<String> episode(Duration before, [Duration? end]) => app.container
        .read(episodeActionsProvider)
        .start(
          child,
          Moment(testNow.subtract(before), 120),
          end: end == null ? null : Moment(testNow.subtract(end), 120),
        );

    test('тече повече от час: пита; нов затваря стария без час', () async {
      final old = await episode(const Duration(hours: 4));
      final id = device.tap(child, tapped);
      await app.controller.start();
      expect(app.kinds, [QuickQuestionKind.stillRunning]);
      expect(app.waiting.single.episode!.id, old);
      expect(await app.episodes(child), hasLength(1));
      expect(device.files, {'$id.start'});

      await app.controller.separate(app.waiting.single);
      final [now, before] = await app.episodes(child);
      expect((now.id, now.startedAt, now.isOpen), (id, tapped, true));
      expect((before.id, before.isEndUnknown), (old, true));
      expect(app.waiting, isEmpty);
      expect(device.files, isEmpty);
    });

    test('тече повече от час: още е същият', () async {
      final old = await episode(const Duration(hours: 4));
      device.tap(child, tapped);
      await app.controller.start();
      await app.controller.same(app.waiting.single);
      final only = (await app.episodes(child)).single;
      expect((only.id, only.isOpen), (old, true));
      expect(only.startedAt, testNow.subtract(const Duration(hours: 4)));
      expect(device.files, isEmpty);
    });

    test('тече по-малко от час: показва се той, без въпрос', () async {
      final old = await episode(const Duration(minutes: 50));
      device.tap(child, tapped);
      await app.controller.start();
      expect((await app.episodes(child)).single.id, old);
      expect(app.waiting, isEmpty);
    });

    test('до 5 минути преди него мести началото, повече пита', () async {
      final open = await episode(Duration.zero);
      device.tap(child, testNow.subtract(const Duration(minutes: 5)));
      await app.controller.start();
      expect(
        (await app.episodes(child)).single.startedAt,
        testNow.subtract(const Duration(minutes: 5)),
      );
      final early = testNow.subtract(const Duration(minutes: 11));
      device.tap(child, early, tail: 2);
      await app.controller.sync();
      expect(app.kinds, [QuickQuestionKind.sameEpisode]);
      await app.controller.same(app.waiting.single);
      final only = (await app.episodes(child)).single;
      expect((only.id, only.startedAt), (open, early));
    });

    test('различни: по-ранният е свършил, без да се знае кога', () async {
      final open = await episode(Duration.zero);
      final early = testNow.subtract(const Duration(minutes: 20));
      final id = device.tap(child, early);
      await app.controller.start();
      await app.controller.separate(app.waiting.single);
      final byId = {for (final e in await app.episodes(child)) e.id: e};
      expect(byId[open]!.isOpen, isTrue);
      expect(byId[id]!.isEndUnknown, isTrue);
    });

    test('приключил близък пристъп: пита', () async {
      await episode(const Duration(minutes: 30), const Duration(minutes: 1));
      device.tap(child, tapped);
      await app.controller.start();
      expect(app.kinds, [QuickQuestionKind.sameEpisode]);
      await app.controller.same(app.waiting.single);
      expect(await app.episodes(child), hasLength(1));
      expect(device.files, isEmpty);
    });
  });

  test('час в бъдещето чака потвърждение и след като дойде', () async {
    final ahead = testNow.add(const Duration(hours: 3));
    final id = device.tap(child, ahead);
    await app.controller.start();
    expect(app.kinds, [QuickQuestionKind.wrongTime]);
    final later = run(now: ahead.add(const Duration(hours: 1)));
    await later.controller.start();
    expect(later.kinds, [QuickQuestionKind.wrongTime]);
    await later.controller.acceptTime(later.waiting.single);
    final episode = (await later.episodes(child)).single;
    expect((episode.id, episode.startedAt), (id, ahead));
  });

  test('сгрешен часовник: предлага истинския час на докосването', () async {
    // Докоснато е преди 7 минути, а часовникът е бил с ден напред.
    device
      ..now = (up: 900000, boot: 4)
      ..tap(
        child,
        testNow.add(const Duration(days: 1)),
        uptime: (up: 480000, boot: 4),
      );
    await app.controller.start();
    final question = app.waiting.single;
    final started = testNow.subtract(const Duration(minutes: 7));
    expect(question.corrected, Moment(started, 120));
    await app.controller.setTime(question, question.corrected!);
    expect((await app.episodes(child)).single.startedAt, started);
    expect(app.waiting, isEmpty);
    expect(device.files, isEmpty);
  });

  test('след рестарт разликата не се знае и не се предлага час', () async {
    device
      ..now = (up: 900000, boot: 5)
      ..tap(
        child,
        testNow.add(const Duration(days: 1)),
        uptime: (up: 480000, boot: 4),
      );
    await app.controller.start();
    expect(app.kinds, [QuickQuestionKind.wrongTime]);
    expect(app.waiting.single.corrected, isNull);
  });

  group('сгрешен минал час', () {
    // Докоснато е преди 7 минути по часовника от включването.
    const QuickUptime tap = (up: 480000, boot: 4);
    final started = testNow.subtract(const Duration(minutes: 7));
    setUp(() => device.now = (up: 900000, boot: 4));

    for (final (name, wrong) in [
      ('часовникът е бил назад', const Duration(days: -400)),
      ('с малко назад', const Duration(minutes: -10)),
      ('часовникът е бил напред', const Duration(minutes: 5)),
    ]) {
      test('$name: пита и предлага истинския', () async {
        device.tap(child, started.add(wrong), uptime: tap);
        await app.controller.start();
        final question = app.waiting.single;
        expect(question.kind, QuickQuestionKind.wrongTime);
        expect(question.corrected, Moment(started, 120));
        expect(await app.episodes(child), isEmpty);
        await app.controller.setTime(question, question.corrected!);
        expect((await app.episodes(child)).single.startedAt, started);
        expect(app.waiting, isEmpty);
      });
    }

    test('пита и след рестарт; „Остави“ важи', () async {
      final at = started.subtract(const Duration(hours: 5));
      device.tap(child, at, uptime: tap);
      await app.controller.start();
      device.now = (up: 1000, boot: 5);
      final again = run();
      await again.controller.start();
      expect(again.kinds, [QuickQuestionKind.wrongTime]);
      await again.controller.acceptTime(again.waiting.single);
      expect((await again.episodes(child)).single.startedAt, at);
    });

    test('малка разлика и друга часова зона не са повод', () async {
      final at = started.subtract(const Duration(seconds: 90));
      device.tap(child, at, offset: -300, uptime: tap);
      await app.controller.start();
      expect(app.waiting, isEmpty);
      final episode = (await app.episodes(child)).single;
      expect((episode.startedAt, episode.startedAtOffset), (at, -300));
    });

    test('изборът на профил не губи часовника', () async {
      final at = started.subtract(const Duration(hours: 5));
      device.tap('', at, uptime: tap);
      await app.controller.start();
      await app.controller.assign(app.waiting.single, child);
      expect(app.kinds, [QuickQuestionKind.wrongTime]);
      expect(app.waiting.single.corrected, Moment(started, 120));
    });
  });

  test('без избрано дете: докосването се пази и пита чие е', () async {
    final id = device.tap('', tapped);
    await app.controller.start();
    expect(app.kinds, [QuickQuestionKind.unassigned]);
    expect(await app.episodes(child), isEmpty);
    await app.controller.assign(app.waiting.single, child);
    final episode = (await app.episodes(child)).single;
    expect((episode.id, episode.startedAt), (id, tapped));
    expect(app.waiting, isEmpty);
  });

  group('„Върни го“, прекъснато по средата', () {
    late String id;
    setUp(() async {
      id = device.tap(child, tapped);
      await app.controller.start();
      device.cancel(id);
      await app.controller.sync();
      expect(app.kinds, [QuickQuestionKind.cancelled]);
    });

    Future<void> comesBack() async {
      final again = run();
      await again.controller.start();
      expect(again.kinds, [QuickQuestionKind.cancelled]);
      await again.controller.restore(again.waiting.single);
      final episode = (await again.episodes(child)).single;
      expect((episode.id, episode.startedAt), (id, tapped));
      expect(again.waiting, isEmpty);
      expect(device.files, isEmpty);
    }

    test('преди отмяната да се махне', () async {
      final question = app.waiting.single;
      final broken = Provider(
        (ref) => QuickRecordTransfer(ref, _NoUncancel(device.folder)),
      );
      await expectLater(
        app.container.read(broken).restore(question),
        throwsStateError,
      );
      expect(device.files, {'$id.start', '$id.cancel'});
      await comesBack();
    });

    test('номерът вече не е сред отменените', () async {
      device.queue.rewrite(id, childId: child, at: Moment(tapped, 120));
      final local = app.container.read(localValuesProvider);
      await local.set('quickRecord.restoring', [id]);
      await local.set('quickRecord.cancelled', null);
      await comesBack();
    });

    test('след като отмяната е махната: връща се без въпрос', () async {
      device.queue
        ..rewrite(id, childId: child, at: Moment(tapped, 120))
        ..uncancel(id);
      await app.container.read(localValuesProvider).set(
        'quickRecord.restoring',
        [id],
      );
      final again = run();
      await again.controller.start();
      expect(again.waiting, isEmpty);
      expect((await again.episodes(child)).single.id, id);
    });
  });

  test('над 20 отменени: никой не губи въпроса си', () async {
    await app.controller.start();
    for (var i = 0; i < 25; i++) {
      final at = testNow.subtract(Duration(hours: 60 - 2 * i));
      final id = device.tap(child, at, tail: i + 1);
      await app.controller.sync();
      device.cancel(id);
      await app.controller.sync();
    }
    expect(app.waiting, hasLength(25));
    final again = run();
    await again.controller.start();
    expect(again.kinds, List.filled(25, QuickQuestionKind.cancelled));
    for (final question in again.waiting) {
      await again.controller.discard(question);
    }
    // Отговорените не остават в базата.
    final local = again.container.read(localValuesProvider);
    expect(await local.get<Object>('quickRecord.cancelled'), isNull);
  });

  group('„Върни го“, когато междувременно е започнат друг', () {
    for (final transferred in [true, false]) {
      test(transferred ? 'след прехвърляне' : 'преди прехвърляне', () async {
        final early = testNow.subtract(const Duration(minutes: 6));
        final id = device.tap(child, early);
        if (!transferred) device.cancel(id);
        await app.controller.start();
        if (transferred) {
          device.cancel(id);
          await app.controller.sync();
        }
        final other = await app.container
            .read(episodeActionsProvider)
            .start(child, Moment(tapped, 120));
        await app.controller.restore(app.waiting.single);
        expect(app.kinds, [QuickQuestionKind.sameEpisode]);
        expect(app.waiting.single.episode!.id, other);
        expect((await app.episodes(child)).single.id, other);

        // Пита и след рестарт; „Различни са“ връща същия запис.
        final again = run();
        await again.controller.start();
        await again.controller.separate(again.waiting.single);
        final byId = {for (final e in await again.episodes(child)) e.id: e};
        expect(byId.keys, unorderedEquals([id, other]));
        expect(byId[id]!.startedAt, early);
        expect(byId[id]!.isEndUnknown, isTrue);
        expect(byId[other]!.isOpen, isTrue);
        expect(again.waiting, isEmpty);
        expect(device.files, isEmpty);
      });
    }

    test('„Същият е“ мести началото и не прави втори', () async {
      final early = testNow.subtract(const Duration(minutes: 6));
      device.cancel(device.tap(child, early));
      await app.controller.start();
      final other = await app.container
          .read(episodeActionsProvider)
          .start(child, Moment(tapped, 120));
      await app.controller.restore(app.waiting.single);
      await app.controller.same(app.waiting.single);
      final only = (await app.episodes(child)).single;
      expect((only.id, only.startedAt), (other, early));
      expect(device.files, isEmpty);
    });
  });

  test('невлязло в базата се брои, а после влиза', () async {
    device.tap(child, tapped);
    await database.customStatement(
      'CREATE TRIGGER stop BEFORE INSERT ON episodes '
      "BEGIN SELECT RAISE(ABORT, 'stop'); END",
    );
    await app.controller.start();
    expect(app.status.failed.single.at!.utc, tapped);
    expect(
      (await app.container.read(unsavedQuickRecordsProvider.future)).single.at,
      Moment(tapped, 120),
    );
    await database.customStatement('DROP TRIGGER stop');
    await app.controller.sync();
    expect(app.status.failed, isEmpty);
    expect(await app.episodes(child), hasLength(1));
  });

  test('старите .tmp се чистят, новите остават', () async {
    final old = device.file('a.start.tmp')..writeAsStringSync('{');
    old.setLastModifiedSync(testNow.subtract(const Duration(days: 2)));
    final fresh = device.file('b.start.tmp')..writeAsStringSync('{');
    fresh.setLastModifiedSync(testNow.subtract(const Duration(minutes: 1)));
    await app.controller.start();
    expect((old.existsSync(), fresh.existsSync()), (false, true));
  });

  test('общият пример: същият вид като в Kotlin и Swift', () async {
    final folder = Directory('test/fixtures/quick_record');
    final sample = folder.listSync().whereType<File>().singleWhere(
      (f) => f.path.endsWith('.start'),
    );
    final action = QuickRecordQueue(folder).read((_) => 0).single;
    expect(p.basename(sample.path), '${action.id}.start');
    expect((action.childId, action.at), ('child-1', Moment(testNow, 120)));
    device.queue.rewrite(action.id, childId: 'child-1', at: action.at!);
    Map<String, Object?> json(File file) =>
        jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    expect(json(device.file('${action.id}.start')), json(sample));
    device.queue.remove(action);

    final expected = json(File('${folder.path}/state.json'));
    await app.container
        .read(settingsProvider.notifier)
        .setLanguage(AppLanguage.english);
    await app.addChild('Второ');
    device.tap(child, tapped);
    await app.controller.start();
    await app.controller.setShowNames(true);
    expect(device.state.keys, expected.keys);
    Map<Object?, Object?> first(Map<String, Object?> state, String key) =>
        switch (state[key]) {
          final List<Object?> list => list.first! as Map,
          final Map<Object?, Object?> map => map.values.first! as Map,
          _ => const {},
        };
    for (final key in ['children', 'open']) {
      expect(first(device.state, key).keys, first(expected, key).keys);
    }
  });

  test('край в приложението обновява widget-а сам', () async {
    final id = device.tap(child, tapped);
    await app.controller.start();
    expect(device.state['open'], isNotEmpty);
    await app.container
        .read(episodesRepositoryProvider)
        .patch(id, EpisodesCompanion(endedAt: Value(testNow)));
    await pumpEventQueue();
    await app.controller.sync();
    expect(device.state['open'], isEmpty);
  });
}

/// Родителят отменя точно след като опашката е прочетена.
class _LateCancel extends QuickRecordQueue {
  _LateCancel(this.device) : super(device.folder);

  final FakeQuickRecordDevice device;

  @override
  List<QuickAction> read(int Function(DateTime utc) offsetAt) {
    final actions = super.read(offsetAt);
    for (final action in actions) {
      if (!action.cancelled) device.cancel(action.id);
    }
    return actions;
  }
}

/// Приложението спира точно преди отмяната да се махне.
class _NoUncancel extends QuickRecordQueue {
  const _NoUncancel(super.directory);

  @override
  void uncancel(String id) => throw StateError('stopped');
}
