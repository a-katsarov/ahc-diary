// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db/open_database.dart';
import '../data/providers.dart';
import '../features/children/child_deletion.dart';
import '../features/quick_record/quick_record_scope.dart';
import '../features/settings/device_gate.dart';
import '../features/video/video_scope.dart';
import '../features/backup/backup_routes.dart';
import '../features/today/today_routes.dart';
import 'database_error_page.dart';
import 'l10n.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class DiaryApp extends ConsumerStatefulWidget {
  const DiaryApp({super.key});

  @override
  ConsumerState<DiaryApp> createState() => _DiaryAppState();
}

class _DiaryAppState extends ConsumerState<DiaryApp>
    with WidgetsBindingObserver {
  late final AppLifecycleListener _lifecycle;
  late final _settings = ref.read(settingsProvider.notifier);

  @override
  void initState() {
    super.initState();
    // Взима се сега: при затваряне известието може да дойде след контейнера.
    _settings;
    WidgetsBinding.instance.addObserver(this);
    // Докато приложението спи, броячите до полунощ не вървят.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref
        ..invalidate(todayProvider)
        ..invalidate(ruleContextProvider),
    );
  }

  /// Родителят е избрал: старият файл го няма и започва празен дневник.
  /// `false`, ако изборът не е записан: тогава нищо не е започнато.
  Future<bool> _startNew({required bool importArchive}) async {
    final router = ref.read(routerProvider);
    try {
      await ref.read(settingsProvider.notifier).startNewDiary();
    } on Object {
      // Без белега на диска видеата от стария дневник биха се изтрили.
      return false;
    }
    ref.invalidate(databaseOpeningProvider);
    try {
      await ref.read(databaseOpeningProvider.future);
    } on Object {
      // Причината е на екрана.
      return true;
    }
    router.go(TodayRoutes.today);
    if (!importArchive) return true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => unawaited(router.push(BackupRoutes.import)))
      ..scheduleFrame();
    return true;
  }

  @override
  void didChangeLocales(List<Locale>? locales) =>
      _settings.phoneLanguageChanged();

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final opening = ref.watch(databaseOpeningProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTaskName,
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: switch (settings.theme) {
        ThemeChoice.system => ThemeMode.system,
        ThemeChoice.light => ThemeMode.light,
        ThemeChoice.dark => ThemeMode.dark,
      },
      locale: Locale(settings.language.code),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) {
        // Екраните не се строят, преди базата да е отворена.
        if (opening.isLoading) return const _Opening();
        if (opening.hasError) {
          final error = opening.error;
          return DatabaseErrorScreens(
            problem: error is DatabaseOpenException
                ? error.problem
                : DatabaseProblem.other,
            onRetry: () => ref.invalidate(databaseOpeningProvider),
            onStartNew: _startNew,
          );
        }
        return DeviceGate(
          router: ref.read(routerProvider),
          child: ChildCleanupScope(
            child: QuickRecordScope(child: VideoScope(child: child!)),
          ),
        );
      },
    );
  }
}

class _Opening extends StatelessWidget {
  const _Opening();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
