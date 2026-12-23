// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:ahc_diary/data/backup/file_exchange.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  late Directory root;
  final file = (
    name: 'diary-backup-2026-12-22.diary',
    mimeType: 'application/octet-stream',
    bytes: Uint8List.fromList([1, 2, 3]),
  );

  setUp(() => root = Directory.systemTemp.createTempSync('exchange_test'));
  tearDown(() => root.deleteSync(recursive: true));

  late List<String> paths;
  Object? failure;
  var status = ShareResultStatus.success;
  setUp(() {
    paths = [];
    failure = null;
    status = ShareResultStatus.success;
  });

  SystemFileExchange exchange(Duration keep) => SystemFileExchange(
    temporaryDirectory: () async => root,
    keepShared: keep,
    clearPicker: () async {
      final folder = Directory('${root.path}/flutter_file_picker');
      if (folder.existsSync()) folder.deleteSync(recursive: true);
    },
    send: (params) async {
      if (failure case final failure?) throw failure;
      paths.addAll([for (final file in params.files!) file.path]);
      // Както прави пакетът на Android.
      File('${root.path}/share_plus/copy')
        ..createSync(recursive: true)
        ..writeAsStringSync('данни');
      return ShareResult('', status);
    },
  );

  test(
    'споделеният файл остава за другото приложение, после се трие',
    () async {
      expect(
        await exchange(const Duration(milliseconds: 300)).share([file]),
        isTrue,
      );
      final shared = File(paths.single);
      expect(shared.readAsBytesSync(), [1, 2, 3]);
      await Future<void>.delayed(const Duration(milliseconds: 800));
      expect(shared.existsSync(), isFalse);
      expect(_files(root), isEmpty, reason: 'и копието на пакета');
    },
  );

  test('копието на пакета остава, докато има по-ново споделяне', () async {
    await exchange(const Duration(minutes: 10)).share([file]);
    final sender = exchange(const Duration(milliseconds: 300));
    await sender.share([file]);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await sender.share([file]);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(File('${root.path}/share_plus/copy').existsSync(), isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(File('${root.path}/share_plus/copy').existsSync(), isFalse);
  });

  test('чистенето при старт маха и копието на пакета', () async {
    final first = exchange(const Duration(minutes: 10));
    await first.share([file]);
    File('${root.path}/share_plus/x.csv').writeAsStringSync('данни');
    File('${root.path}/друго.txt').writeAsStringSync('чуждо');
    await exchange(const Duration(minutes: 10)).clean();
    expect(
      [for (final left in root.listSync()) left.path],
      ['${root.path}/друго.txt'],
    );
    await first.clean();
  });

  test('чистенето маха и файла от прекъснато „Запази“ на iOS', () async {
    final left = File('${root.path}/flutter_file_picker/uuid/дневник.xlsx')
      ..createSync(recursive: true);
    await exchange(const Duration(minutes: 10)).clean();
    expect(left.existsSync(), isFalse);
  });

  test('чистенето не пипа избор, който още тече', () async {
    final before = FilePickerPlatform.instance;
    addTearDown(() => FilePickerPlatform.instance = before);
    final picker = FilePickerPlatform.instance = _OpenPicker();
    final sender = exchange(const Duration(minutes: 10));
    final picked = File('${root.path}/flutter_file_picker/uuid/избран.diary')
      ..createSync(recursive: true);
    final choice = sender.pick();
    await pumpEventQueue();
    // Както при старт: с друг обект.
    await exchange(const Duration(minutes: 10)).clean();
    expect(picked.existsSync(), isTrue);
    picker.answer.complete(null);
    expect(await choice, isNull);
    expect(picked.existsSync(), isFalse);
  });

  test('ново споделяне не трие предишния файл', () async {
    final sender = exchange(const Duration(minutes: 10));
    await sender.share([file]);
    await sender.share([file]);
    expect(paths, hasLength(2));
    for (final path in paths) {
      expect(File(path).existsSync(), isTrue);
    }
    await sender.clean();
    expect(File(paths.first).existsSync(), isFalse);
  });

  test('при грешка не остава файл', () async {
    failure = Exception('няма приложение');
    await expectLater(
      exchange(const Duration(minutes: 10)).share([file]),
      throwsException,
    );
    expect(_files(root), isEmpty);
  });

  test('отказаното споделяне се чисти веднага', () async {
    status = ShareResultStatus.dismissed;
    expect(await exchange(const Duration(minutes: 10)).share([file]), isFalse);
    expect(_files(root), isEmpty);
  });
}

List<File> _files(Directory root) =>
    root.listSync(recursive: true).whereType<File>().toList();

/// Прозорецът за избор е отворен, докато тестът не отговори.
class _OpenPicker extends FilePickerPlatform {
  final answer = Completer<PlatformFile?>();

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) => answer.future;
}
