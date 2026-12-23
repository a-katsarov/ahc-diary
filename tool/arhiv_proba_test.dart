// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';
import 'dart:typed_data';

import 'package:ahc_diary/data/backup/archive_videos.dart';
import 'package:ahc_diary/data/db/database_key.dart';
import 'package:ahc_diary/data/repositories/observations_repository.dart';
import 'package:ahc_diary/data/video/video_service.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/data/backup/backup_support.dart';
import '../test/data/video/video_support.dart';

// Прави измислени архиви за tool/proba_release.sh, с парола на латиница: през
// adb не може да се въведе кирилица.
//   OUT=папка TMPDIR=папка-на-диска flutter test tool/arhiv_proba_test.dart
// Големият е около 450 MB, затова TMPDIR не бива да е в паметта.

/// Същата е в tool/proba_release.sh.
const _password = 'cloud-bridge-pear-lamp-north-hammer';

void main() {
  final out = Platform.environment['OUT'];

  test('архиви за пробата', skip: out == null, () async {
    for (final (name, videoCount) in [('malak', 0), ('golyam', 3)]) {
      final phone = Phone('mum');
      final sender = VideoPhone();
      final child = await phone.addChild('ImportedMarker');
      final start = DateTime.utc(2026, 12, 20, 9);
      final episode = (await phone.episodes.byId(
        await phone.addEpisode(child, start),
      ))!;
      final service = VideoService(
        db: phone.db,
        episodes: phone.episodes,
        attachments: AttachmentsRepository(phone.db, phone.stamp),
        store: sender.store,
        clock: Phone.tick,
      );
      final bytes = Uint8List(150 * 1000 * 1000);
      for (var i = 0; i < bytes.length; i++) {
        bytes[i] = (i * 31 + 7) & 255;
      }
      for (var i = 0; i < videoCount; i++) {
        await service.add(
          episode,
          sender.recording(bytes),
          takenAt: Moment(start, 120),
          duration: const Duration(minutes: 1),
        );
      }
      final videos = videoCount == 0
          ? null
          : ArchiveVideos(
              key: generateDatabaseKey(),
              files: [
                for (final video in await AttachmentsRepository(
                  phone.db,
                  phone.stamp,
                ).forChild(child))
                  (fileName: video.fileName, byteSize: video.byteSize),
              ],
            );
      final main = await phone.service.create(
        password: _password,
        videos: videos,
      );
      final target = File('$out/$name.diary');
      if (videos == null) {
        target.writeAsBytesSync(main);
      } else {
        await writeArchiveWithVideos(
          target: target,
          main: main,
          videos: videos,
          store: sender.store,
          run: runHere,
        );
      }
    }
  }, timeout: const Timeout(Duration(minutes: 6)));
}
