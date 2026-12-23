// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../../app/l10n.dart';
import '../../../domain/time.dart';

/// Името на файла: без името на детето и без диагнозата.
String reportFileName(AppLocalizations l10n, List<Day> days) =>
    '${l10n.appFileName}-${days.first}-${days.last}.pdf';

/// Само нашите отчети, на двата езика; чужди файлове не се пипат.
final _reportFile = RegExp(
  r'^[^\s/]+-\d{4}-\d{2}-\d{2}-\d{4}-\d{2}-\d{2}\.pdf$',
);

/// Печат и споделяне през системните прозорци. В тестове се подменя.
abstract interface class ReportOutput {
  Future<void> printPdf(Uint8List bytes, String fileName);

  /// [origin] е бутонът: на iPad прозорецът излиза от него.
  Future<void> sharePdf(Uint8List bytes, String fileName, Rect origin);

  /// Трие останалите от споделяне файлове.
  Future<void> cleanUp();
}

final reportOutputProvider = Provider<ReportOutput>((ref) => systemOutput());

ReportOutput systemOutput() => SystemReportOutput(
  folders: () async => [
    // Android: пакетът printing пише в cache/share.
    Directory(p.join((await getTemporaryDirectory()).path, 'share')),
    // iOS: пише направо в tmp.
    if (Platform.isIOS) Directory.systemTemp,
  ],
);

/// При старт: PDF, останал от споделяне, ако приложението е било спряно преди
/// да го изтрие.
Future<void> cleanReportFiles([ReportOutput? output]) async {
  try {
    await (output ?? systemOutput()).cleanUp();
  } on FileSystemException {
    // Ще се опита пак при следващото споделяне и при следващия старт.
  } on PlatformException {
    // Също.
  }
}

class SystemReportOutput implements ReportOutput {
  SystemReportOutput({required this.folders, this.share = _systemShare});

  final Future<List<Directory>> Function() folders;
  final Future<void> Function(Uint8List bytes, String name, Rect origin) share;

  static Future<void> _systemShare(Uint8List bytes, String name, Rect origin) =>
      Printing.sharePdf(bytes: bytes, filename: name, bounds: origin);

  /// Споделянето не казва кога другото приложение е прочело файла.
  static const _keepShared = Duration(minutes: 10);

  Timer? _timer;

  @override
  Future<void> printPdf(Uint8List bytes, String fileName) => Printing.layoutPdf(
    name: fileName,
    format: PdfPageFormat.a4,
    // Страниците вече са подредени за A4; принтерът само ги мащабира.
    dynamicLayout: false,
    onLayout: (_) => bytes,
  );

  @override
  Future<void> sharePdf(Uint8List bytes, String fileName, Rect origin) async {
    await cleanUp();
    try {
      await share(bytes, fileName, origin);
    } finally {
      // И при грешка файлът може вече да е записан.
      _timer = Timer(_keepShared, cleanUp);
    }
  }

  @override
  Future<void> cleanUp() async {
    _timer?.cancel();
    for (final folder in await folders()) {
      if (!await folder.exists()) continue;
      await for (final file in folder.list(followLinks: false)) {
        if (file is! File || !_reportFile.hasMatch(p.basename(file.path))) {
          continue;
        }
        try {
          await file.delete();
        } on FileSystemException {
          // Още е отворен: остава за следващото чистене.
        }
      }
    }
  }
}
