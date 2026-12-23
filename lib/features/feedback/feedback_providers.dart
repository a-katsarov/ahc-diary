// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/device/crash_log.dart';
import '../../data/providers.dart';
import 'feedback_config.dart';
import 'feedback_letter.dart';

final feedbackAddressProvider = Provider<String>((ref) => feedbackAddress);

/// Отваря пощата на телефона; `false`, когато няма такава.
final mailOpenerProvider = Provider<Future<bool> Function(Uri)>(
  (ref) => (uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  },
);

final feedbackDraftProvider = NotifierProvider<FeedbackDrafts, FeedbackDraft>(
  FeedbackDrafts.new,
);

class FeedbackDrafts extends Notifier<FeedbackDraft> {
  /// Стои ли още „Отмени“ за изчистеното съобщение, и при нов екран.
  bool canRestore = false;

  @override
  FeedbackDraft build() => const FeedbackDraft();

  void change(FeedbackDraft Function(FeedbackDraft) update) =>
      state = update(state);
}

/// Описанията към момента, в който екранът е отворен.
final crashReportsProvider =
    NotifierProvider.autoDispose<CrashReports, List<CrashReport>>(
      CrashReports.new,
    );

class CrashReports extends Notifier<List<CrashReport>> {
  @override
  List<CrashReport> build() => ref.watch(crashLogProvider).reports;

  void clear() {
    ref.read(crashLogProvider).clear();
    ref.read(crashOfferProvider.notifier).close();
    state = const [];
  }
}

/// За какво да се пита на „Днес“; празно, когато няма за какво.
final crashOfferProvider = NotifierProvider<CrashOffer, List<CrashReport>>(
  CrashOffer.new,
);

class CrashOffer extends Notifier<List<CrashReport>> {
  @override
  List<CrashReport> build() =>
      ref.watch(crashLogProvider).reports.where((r) => r.asks).toList();

  void close() => state = const [];

  void decline() {
    ref.read(crashLogProvider).clear();
    close();
  }
}

/// Базата наистина е отворена и може да се каже, че записаното стои.
final recordsAreSafeProvider = Provider<bool>((ref) {
  final opening = ref.watch(databaseOpeningProvider);
  return opening.hasValue && !opening.hasError;
});
