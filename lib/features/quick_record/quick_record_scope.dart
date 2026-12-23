// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../data/device/quick_record_device.dart';
import '../../data/providers.dart';
import '../daily/daily_routes.dart';
import '../episode/episode_actions.dart';
import '../episode/episode_routes.dart';
import 'quick_record_controller.dart';
import 'quick_record_routes.dart';

/// Прехвърля бързите записи при старт и при връщане в приложението и отваря
/// мястото, избрано от widget-а. Стои над екраните, след отворената база.
class QuickRecordScope extends ConsumerStatefulWidget {
  const QuickRecordScope({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<QuickRecordScope> createState() => _QuickRecordScopeState();
}

class _QuickRecordScopeState extends ConsumerState<QuickRecordScope> {
  late final AppLifecycleListener _lifecycle;
  late final QuickRecordDevice _device;

  /// За кои докосвания родителят вече е попитан при това отваряне.
  final _asked = <String>{};

  @override
  void initState() {
    super.initState();
    _device = ref.read(quickRecordDeviceProvider);
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(_resume()));
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_start()));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _device.onAction(null);
    super.dispose();
  }

  Future<void> _start() async {
    if (!mounted) return;
    await ref.read(quickRecordProvider.notifier).start();
    if (!mounted) return;
    _device.onAction(() => unawaited(_resume()));
    await _open();
  }

  Future<void> _resume() async {
    if (!ref.read(quickRecordProvider).available) return;
    await ref.read(quickRecordProvider.notifier).sync();
    await _open();
  }

  Future<void> _open() async {
    if (!mounted || !ref.read(quickRecordProvider).available) return;
    final target = await _device.takeTarget();
    if (!mounted) return;
    const episode = 'episode:';
    if (target == 'daily') {
      _push(DailyRoutes.entry());
    } else if (target != null && target.startsWith(episode)) {
      final open = await ref
          .read(episodeActionsProvider)
          .openEpisode(target.substring(episode.length));
      if (!mounted) return;
      if (open != null) _push(EpisodeRoutes.liveOf(open.id));
    }
    // Отмяната на вече попитано докосване е нов въпрос.
    final waiting = {
      for (final question in ref.read(quickRecordProvider).waiting)
        '${question.kind.name} ${question.action.id}',
    };
    final choose =
        target == 'setup' &&
        (ref.read(childrenProvider).value ?? const []).length > 1;
    if (!choose) {
      if (waiting.difference(_asked).isEmpty) return;
      // Докато тече пристъп, въпросът не застава пред него: чака в „Днес“.
      if (await _isRunning()) return;
      if (!mounted) return;
    }
    _asked.addAll(waiting);
    _push(QuickRecordRoutes.lockScreen);
  }

  Future<bool> _isRunning() async {
    final actions = ref.read(episodeActionsProvider);
    for (final child in await ref.read(childrenProvider.future)) {
      if (await actions.openEpisode(child.id) != null) return true;
    }
    return false;
  }

  /// Върху отворения екран, за да не се загуби започната форма.
  void _push(String location) {
    final router = ref.read(routerProvider);
    final here = router.routerDelegate.currentConfiguration;
    if (here.isNotEmpty && here.last.matchedLocation == location) return;
    unawaited(router.push(location));
  }

  @override
  Widget build(BuildContext context) {
    // Без слушател Riverpod спира следенето на промените за widget-а.
    ref.listen(quickRecordProvider, (_, _) {});
    return widget.child;
  }
}
