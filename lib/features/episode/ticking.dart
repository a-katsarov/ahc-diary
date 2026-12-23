// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../data/providers.dart';
import 'episode_times.dart';

/// Прерисува се всяка секунда с часа от часовника. Времето винаги е разлика
/// от записаното начало, затова преживява затваряне и рестарт.
class Ticking extends ConsumerStatefulWidget {
  const Ticking({super.key, required this.builder});

  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  ConsumerState<Ticking> createState() => _TickingState();
}

class _TickingState extends ConsumerState<Ticking> {
  late final Timer _timer = Timer.periodic(
    const Duration(seconds: 1),
    (_) => setState(() {}),
  );

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, ref.watch(clockProvider)());
}

/// Изминалото време на текущ пристъп. Екранният четец чете минутите, а не
/// всяка секунда.
class ElapsedClock extends StatelessWidget {
  const ElapsedClock({super.key, required this.since, required this.style});

  final DateTime since;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Ticking(
    builder: (context, now) {
      final elapsed = now.toUtc().difference(since);
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          elapsedText(elapsed),
          semanticsLabel: context.formats.duration(elapsed),
          style: style?.copyWith(
            color: Colors.white,
            fontFeatures: const [
              FontFeature.liningFigures(),
              FontFeature.tabularFigures(),
            ],
          ),
        ),
      );
    },
  );
}
