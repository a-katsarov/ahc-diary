// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';
import 'dart:typed_data';

import 'package:ahc_diary/data/db/database_key.dart';
import 'package:ahc_diary/data/video/free_space.dart';
import 'package:ahc_diary/data/video/video_cipher.dart';
import 'package:ahc_diary/data/video/video_failure.dart';
import 'package:ahc_diary/data/video/video_limits.dart';
import 'package:ahc_diary/data/video/video_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'video_support.dart';

void main() {
  late VideoPhone phone;
  setUp(() => phone = VideoPhone());

  Future<StoredVideo> saved([Uint8List? bytes]) async {
    final recording = phone.recording(bytes);
    final video = await phone.store.save(recording);
    phone.store.settle([video.fileName]);
    await phone.store.discard(recording);
    return video;
  }

  File fileOf(StoredVideo video) => phone.store.file(video.fileName);

  group('шифроване', () {
    // Около границата на парчето: там се крият грешките.
    for (final length in [
      1,
      videoChunkLength - 1,
      videoChunkLength,
      videoChunkLength + 1,
      3 * videoChunkLength,
      200000,
    ]) {
      test('$length байта се връщат същите', () async {
        final bytes = VideoPhone.content(length);
        final video = await saved(bytes);
        expect(video.byteSize, length);
        expect(fileOf(video).lengthSync(), sealedVideoLength(length));
        expect(plainVideoLength(sealedVideoLength(length)), length);
        final copy = await phone.store.openCopy(video.fileName);
        expect(copy.readAsBytesSync(), bytes);
        await phone.store.closeCopy(copy);
      });
    }

    test('на диска няма открито съдържание, оригиналът го няма', () async {
      final video = await saved();
      expect(phone.plain, isEmpty);
      final sealed = fileOf(video).readAsBytesSync();
      final start = VideoPhone.content(32);
      for (var i = 0; i + 32 <= sealed.length; i++) {
        if (sealed[i] == start[0] && sealed[i + 1] == start[1]) {
          expect(sealed.sublist(i, i + 32), isNot(start));
        }
      }
    });

    test(
      'ключът е един за телефона, а две еднакви видеа са различни',
      () async {
        final first = await saved();
        final key = phone.keys.key;
        final second = await saved();
        expect(isDatabaseKey(key!), isTrue);
        expect(phone.keys.key, key);
        expect(
          fileOf(first).readAsBytesSync(),
          isNot(fileOf(second).readAsBytesSync()),
        );
      },
    );

    test('без ключ и с друг ключ не се отваря', () async {
      final video = await saved();
      phone.keys.key = null;
      await expectLater(
        phone.store.openCopy(video.fileName),
        failsWithVideo(VideoProblem.noKey),
      );
      // Гледането не прави нов ключ на мястото на липсващия.
      expect(phone.keys.key, isNull);
      phone.keys.key = generateDatabaseKey();
      await expectLater(
        phone.store.openCopy(video.fileName),
        failsWithVideo(VideoProblem.damaged),
      );
      expect(phone.plain, isEmpty);
    });

    test('грешка в хранилището не сменя ключа и не оставя запис', () async {
      await saved();
      final key = phone.keys.key;
      phone.keys.failure = StateError('locked');
      await expectLater(
        phone.store.save(phone.recording()),
        failsWithVideo(VideoProblem.noKey),
      );
      phone.keys.failure = null;
      expect(phone.keys.key, key);
      expect(phone.plain, ['REC1.mp4']);
      expect(phone.names(phone.videos), hasLength(1));
    });

    test('сменен байт се открива навсякъде във файла', () async {
      final video = await saved();
      final file = fileOf(video);
      final good = file.readAsBytesSync();
      for (final at in [
        0,
        8,
        12,
        40,
        videoChunkLength,
        videoChunkLength + 60,
        good.length - 1,
      ]) {
        file.writeAsBytesSync([...good]..[at] ^= 1);
        await expectLater(
          phone.store.openCopy(video.fileName),
          failsWithVideo(VideoProblem.damaged),
          reason: 'байт $at',
        );
      }
      expect(phone.plain, isEmpty);
    });

    test('отрязан, удължен и празен файл се откриват', () async {
      final video = await saved();
      final file = fileOf(video);
      final good = file.readAsBytesSync();
      const sealedChunk = videoChunkLength + 17;
      for (final bytes in [
        <int>[],
        good.sublist(0, 20),
        good.sublist(0, 33 + sealedChunk),
        good.sublist(0, 33 + 2 * sealedChunk),
        good.sublist(0, good.length - 1),
        [...good, 0],
      ]) {
        file.writeAsBytesSync(bytes);
        await expectLater(
          phone.store.openCopy(video.fileName),
          failsWithVideo(VideoProblem.damaged),
          reason: '${bytes.length} байта',
        );
      }
      expect(phone.plain, isEmpty);
    });

    test('видео на мястото на друго не се отваря', () async {
      final first = await saved();
      final second = await saved();
      fileOf(first).copySync(fileOf(second).path);
      await expectLater(
        phone.store.openCopy(second.fileName),
        failsWithVideo(VideoProblem.damaged),
      );
    });
  });

  test('размерът е според файла', () async {
    final video = await saved();
    expect(phone.store.sizeOf(video.fileName), 200000);
    fileOf(video).writeAsBytesSync([1, 2, 3]);
    expect(phone.store.sizeOf(video.fileName), isNull);
  });

  test('липсващ файл и чуждо име дават „няма го“', () async {
    for (final name in [
      '01900000-0000-7000-8000-000000000000.vid',
      '../diary.db',
      '/etc/passwd',
      '',
    ]) {
      expect(phone.store.has(name), isFalse);
      await expectLater(
        phone.store.openCopy(name),
        failsWithVideo(VideoProblem.missing),
      );
    }
  });

  test('чуждо име не трие нищо', () async {
    final database = File(p.join(phone.root.path, 'diary', 'diary.db'))
      ..createSync(recursive: true);
    await phone.store.delete('../diary.db');
    expect(database.existsSync(), isTrue);
  });

  test('празен запис не става видео', () async {
    await expectLater(
      phone.store.save(phone.recording(const [])),
      failsWithVideo(VideoProblem.cannotSave),
    );
    expect(phone.names(phone.videos), isEmpty);
  });

  test('прекъснато записване не оставя файл с истинското име', () async {
    const name = '01900000-0000-7000-8000-000000000001.vid';
    await expectLater(
      phone.store.receive(name, (target) async {
        target.writeAsBytesSync([1, 2, 3]);
        throw const FileSystemException('no space');
      }),
      throwsA(isA<FileSystemException>()),
    );
    expect(phone.names(phone.videos), isEmpty);
  });

  test('пълен диск се казва с думите си', () {
    FileSystemException error(int? code) =>
        FileSystemException('x', '', code == null ? null : OSError('', code));
    expect(saveProblem(error(28)), VideoProblem.noSpace);
    expect(saveProblem(error(13)), VideoProblem.cannotSave);
    expect(saveProblem(error(null)), VideoProblem.cannotSave);
  });

  test('изгубен ключ: нов само след съгласие, старите остават', () async {
    expect(await phone.store.isKeyLost(), isFalse);
    final old = await saved();
    final first = phone.keys.key;
    expect(await phone.store.isKeyLost(), isFalse);
    phone.keys.key = null;
    expect(await phone.store.isKeyLost(), isTrue);
    final recording = phone.recording();
    await expectLater(
      phone.store.save(recording),
      failsWithVideo(VideoProblem.keyLost),
    );
    expect(phone.keys.key, isNull);
    expect(phone.nextKeys.key, isNull);
    expect(recording.existsSync(), isTrue);

    final next = await phone.store.save(recording, replaceLostKey: true);
    // Новият е под второ име; мястото на стария остава празно.
    expect(phone.keys.key, isNull);
    expect(phone.nextKeys.key, isNotNull);
    expect(phone.names(phone.videos), {old.fileName, next.fileName});
    await phone.store.closeCopy(await phone.store.openCopy(next.fileName));
    await expectLater(
      phone.store.openCopy(old.fileName),
      failsWithVideo(VideoProblem.damaged),
    );

    // Старият ключ се появява пак: и двете се отварят, новите са с втория.
    phone.keys.key = first;
    final latest = await phone.store.save(phone.recording());
    for (final video in [old, next, latest]) {
      await phone.store.closeCopy(await phone.store.openCopy(video.fileName));
    }
    expect(phone.keys.key, first);
    phone.keys.key = null;
    await phone.store.closeCopy(await phone.store.openCopy(latest.fileName));
  });

  test('нечетлив стар ключ не се презаписва', () async {
    phone.keys.key = 'повредено';
    await phone.store.save(phone.recording());
    expect(phone.keys.key, 'повредено');
    expect(isDatabaseKey(phone.nextKeys.key!), isTrue);
  });

  group('почистване', () {
    test('снимането в момента и чакащото решение не се чистят', () async {
      final ios = Directory(p.join(phone.temporary.path, 'camera', 'videos'))
        ..createSync(recursive: true);
      final apple = File(p.join(ios.path, 'REC_1.mp4'))..writeAsBytesSync([1]);
      final current = phone.recording();
      phone.store.beginRecording();
      await phone.store.cleanTemporary();
      expect([current.existsSync(), apple.existsSync()], [true, true]);

      phone.store.endRecording(current);
      await phone.store.cleanTemporary();
      expect([current.existsSync(), apple.existsSync()], [true, false]);

      await phone.store.discard(current);
      expect(phone.plain, isEmpty);
    });

    test('снимка на опаковка се чисти като видео, на двете системи', () async {
      final ios = Directory(p.join(phone.temporary.path, 'camera', 'pictures'))
        ..createSync(recursive: true);
      final apple = File(p.join(ios.path, 'CAP_1.jpg'))..writeAsBytesSync([1]);
      final android = File(p.join(phone.temporary.path, 'CAP12.jpg'))
        ..writeAsBytesSync([1]);
      final foreign = File(p.join(phone.temporary.path, 'other.jpg'))
        ..writeAsBytesSync([1]);
      phone.store.beginRecording();
      await phone.store.cleanTemporary();
      expect([android.existsSync(), apple.existsSync()], [true, true]);

      phone.store.endRecording(android);
      await phone.store.cleanTemporary();
      expect([android.existsSync(), apple.existsSync()], [true, false]);

      await phone.store.discard(android);
      expect(android.existsSync(), isFalse);
      android.writeAsBytesSync([1]);
      await phone.store.cleanTemporary();
      expect([android.existsSync(), foreign.existsSync()], [false, true]);
    });

    test('след неуспешно спиране останалото се чисти', () async {
      phone.recording();
      phone.store
        ..beginRecording()
        ..endRecording();
      await phone.store.cleanTemporary();
      expect(phone.plain, isEmpty);
    });

    test(
      'при старт: заснетото и гледаното си отиват, чуждото остава',
      () async {
        phone.recording();
        phone.recording(null, 'друго.mp4');
        final folder = Directory(p.join(phone.temporary.path, 'diary-video'))
          ..createSync();
        File(p.join(folder.path, 'old.mp4')).writeAsBytesSync([1]);
        Directory(p.join(phone.temporary.path, 'camera', 'videos'))
            .createSync(recursive: true);
        await phone.store.cleanTemporary();
        expect(phone.names(phone.temporary), {
          'друго.mp4',
          'diary-video',
          'camera',
        });
        expect(folder.listSync(), isEmpty);
      },
    );

    test('не пипа видеото, което се гледа', () async {
      final video = await saved();
      final copy = await phone.store.openCopy(video.fileName);
      await phone.store.cleanTemporary();
      expect(copy.existsSync(), isTrue);
      await phone.store.closeCopy(copy);
      expect(phone.plain, isEmpty);
    });

    test('трие само наши файлове без запис', () async {
      final kept = await saved();
      final orphan = await saved();
      File('${fileOf(kept).path}.part').writeAsBytesSync([1]);
      File(p.join(phone.videos.path, 'бележка.txt')).writeAsStringSync('x');
      final deleted = await phone.store.keepOnly({
        kept.fileName,
      }, await phone.store.settled());
      expect(deleted, 2);
      expect(phone.names(phone.videos), {kept.fileName, 'бележка.txt'});
      expect(phone.store.has(orphan.fileName), isFalse);
    });

    test('видео без ред в базата още не е сираче', () async {
      final video = await phone.store.save(phone.recording());
      expect(await phone.store.settled(), isEmpty);
      phone.store.settle([video.fileName]);
      expect(await phone.store.settled(), hasLength(1));
    });

    test('без папка няма какво да се чисти', () async {
      expect(await phone.store.settled(), isEmpty);
    });
  });

  group('място', () {
    test('свободното място съвпада с това на системата', () async {
      final free = freeSpace(phone.root)!;
      final df = await Process.run('df', [
        '--output=avail',
        '-B1',
        phone.root.path,
      ]);
      final expected = int.parse('${df.stdout}'.trim().split('\n').last.trim());
      // Други процеси пишат в същото време.
      expect((free - expected).abs(), lessThan(500 * 1000 * 1000));
      expect(freeSpace(Directory('/няма/такава')), isNull);
    });

    test('при малко място снимането е по-кратко, а без място не започва', () {
      const megabyte = 1000 * 1000;
      expect(allowedVideoDuration(null), maxVideoDuration);
      expect(allowedVideoDuration(1000 * megabyte), maxVideoDuration);
      expect(allowedVideoDuration(0), Duration.zero);
      expect(allowedVideoDuration(110 * megabyte), Duration.zero);
      final some = allowedVideoDuration(200 * megabyte);
      expect(some, greaterThan(minVideoDuration));
      expect(some, lessThan(maxVideoDuration));
    });
  });
}
