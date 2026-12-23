// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:math' show max;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';
import 'backup_providers.dart';

/// „Последен архив: преди 9 дни…“ за тази страница и за „Още“. При няколко
/// деца е за това, чийто архив е най-стар, с името му.
class LastBackupHint extends ConsumerWidget {
  const LastBackupHint({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final days = ref.watch(lastBackupProvider);
    final children = ref.watch(childrenProvider).value ?? const [];
    final today = ref.watch(todayProvider);
    int? agoOf(String id) => switch (days[id]) {
      final day? => max(0, today.daysSince(day)),
      null => null,
    };
    // Дете без архив е преди всяко друго.
    final oldest = [...children]
      ..sort((a, b) {
        final first = agoOf(a.id), second = agoOf(b.id);
        if (first == null || second == null) {
          return (first == null ? 0 : 1) - (second == null ? 0 : 1);
        }
        return second.compareTo(first);
      });
    final child = oldest.firstOrNull;
    final ago = child == null ? null : agoOf(child.id);
    final named = children.length > 1;
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 12),
      child: Hint(switch (ago) {
        null when named => l10n.backupLastNoneFor(child!.name),
        null => l10n.backupLastNone,
        final ago when named => l10n.backupLastFor(child!.name, ago),
        final ago => l10n.backupLast(ago),
      }),
    );
  }
}
