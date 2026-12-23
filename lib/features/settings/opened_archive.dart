// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/backup/backup_failure.dart';
import '../../data/backup/file_exchange.dart';
import '../../data/device/opened_archive.dart';
import '../../widgets/widgets.dart';
import '../backup/backup_providers.dart';
import '../backup/import_page.dart';
import 'settings_routes.dart';

/// Архивът, отворен от поща или чат, докато чака родителя. Нищо не се внася,
/// преди той да е въвел паролата и да е потвърдил прегледа.
final openedArchiveProvider = NotifierProvider<OpenedArchive, ArrivedArchive?>(
  OpenedArchive.new,
);

/// Отказът от телефона с думите на внасянето.
BackupProblem backupProblemOf(ArrivalProblem? problem) => switch (problem) {
  ArrivalProblem.foreign => BackupProblem.notBackup,
  ArrivalProblem.noSpace => BackupProblem.noSpace,
  ArrivalProblem.unreadable || null => BackupProblem.unreadable,
};

/// Телефонът още копира отворения файл.
final archiveCopyingProvider = NotifierProvider<_Fact<bool>, bool>(
  () => _Fact(false),
);

/// Защо последният файл е отказан, докато друг добър чака.
final archiveRefusalProvider =
    NotifierProvider<_Fact<ArrivalProblem?>, ArrivalProblem?>(
      () => _Fact(null),
    );

class _Fact<T> extends Notifier<T> {
  _Fact(this._first);

  final T _first;

  @override
  T build() => _first;

  // ignore: use_setters_to_change_properties
  void set(T value) => state = value;
}

class OpenedArchive extends Notifier<ArrivedArchive?> {
  ArchiveArrivals get _arrivals => ref.read(archiveArrivalsProvider);

  @override
  ArrivedArchive? build() {
    final arrivals = ref.watch(archiveArrivalsProvider)..onArrival(_take);
    ref.onDispose(() => arrivals.onArrival(null));
    unawaited(Future.microtask(_take));
    return null;
  }

  Future<void> _last = Future.value();

  /// Едно по едно: чистенето не бива да засегне току-що поет файл.
  Future<void> _inTurn(Future<void> Function() action) =>
      _last = _last.then((_) => action()).then((_) {}, onError: (_) {});

  Future<void> _take() => _inTurn(() async {
    final (:archive, :copying) = await _arrivals.take();
    if (!ref.mounted) return;
    ref.read(archiveCopyingProvider.notifier).set(copying);
    if (archive?.problem != null && state?.file != null) {
      // Добрият, който чака, остава.
      ref.read(archiveRefusalProvider.notifier)
        ..set(null)
        ..set(archive?.problem);
    } else if (archive != null) {
      state = archive;
    }
    // И останалите от спряно по средата приложение.
    await _arrivals.clean(keep: state?.file);
  });

  /// Екранът за внасяне поема файла; второ извикване няма какво да вземе.
  Future<IncomingFile> open() async {
    final arrived = state;
    state = null;
    if (arrived?.file case final file?) {
      return ref.read(fileExchangeProvider).open(file, arrived!.name);
    }
    throw BackupException(backupProblemOf(arrived?.problem));
  }

  /// Родителят не иска да чака файла.
  Future<void> cancel() async {
    ref.read(archiveCopyingProvider.notifier).set(false);
    await _arrivals.cancel();
  }

  Future<void> discard() async {
    state = null;
    await _inTurn(() => _arrivals.clean(keep: state?.file));
  }
}

/// Екранът за внасяне с вече дошъл файл. Чий е дневникът се пита там, след
/// паролата: чак тогава се вижда дали детето е познато.
class OpenedArchivePage extends ConsumerWidget {
  const OpenedArchivePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ImportPage(opened: ref.read(openedArchiveProvider.notifier).open);
}

/// На „Днес“: архивът е дошъл по време на пристъп или на друго внасяне и чака.
class OpenedArchiveCard extends ConsumerStatefulWidget {
  const OpenedArchiveCard({super.key});

  static final _built = <BuildContext>[];

  /// Последно построената карта, за да се покаже, ако е под видимата част. Без
  /// GlobalKey: докато екраните се сменят, „Днес“ може да е построен два пъти.
  static BuildContext? get onToday => _built.lastOrNull;

  @override
  ConsumerState<OpenedArchiveCard> createState() => _OpenedArchiveCardState();
}

class _OpenedArchiveCardState extends ConsumerState<OpenedArchiveCard> {
  @override
  void initState() {
    super.initState();
    OpenedArchiveCard._built.add(context);
  }

  @override
  void dispose() {
    OpenedArchiveCard._built.remove(context);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (ref.watch(openedArchiveProvider) == null) {
      if (!ref.watch(archiveCopyingProvider)) return const SizedBox.shrink();
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(l10n.settingsArchiveCopying),
            ),
            const SizedBox(height: 12),
            SecondaryButton(
              label: l10n.commonCancel,
              onPressed: ref.read(openedArchiveProvider.notifier).cancel,
            ),
          ],
        ),
      );
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // На „Днес“ няма друго съобщение за екранния четец.
          Semantics(
            liveRegion: true,
            child: CardTitle(
              l10n.settingsArchiveWaiting,
              icon: isLargeText(context) ? null : Icons.download_outlined,
              tone: BadgeTone.leaf,
            ),
          ),
          Text(l10n.settingsArchiveWaitingBody),
          const SizedBox(height: 12),
          SecondaryButton(
            label: l10n.settingsArchiveReview,
            onPressed: () => context.push(SettingsRoutes.openedArchive),
          ),
          SecondaryButton(
            label: l10n.settingsArchiveDiscard,
            onPressed: ref.read(openedArchiveProvider.notifier).discard,
          ),
        ],
      ),
    );
  }
}
