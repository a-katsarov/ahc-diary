// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../data/backup/diary_rows.dart';
import '../../data/providers.dart';
import '../../data/repositories/history_rows.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import 'details_page.dart';
import 'record_history.dart';

typedef _Query = ({String childId, String table, String? id, Day? day});

/// Само редовете на записа или деня. Чете се при всяко отваряне.
final _rowsProvider = FutureProvider.autoDispose.family<DiaryRows, _Query>((
  ref,
  query,
) {
  final rows = HistoryRows(ref.watch(databaseProvider));
  return switch (query.day) {
    final day? => rows.ofDay(query.childId, day),
    null => rows.ofRecord(query.childId, query.table, query.id ?? ''),
  };
}, retry: (_, _) => null);

/// Какво е пишело преди, кога и от кого е сменено. За един запис или, с
/// [day], за целия дневен запис. Само за четене.
class HistoryPage extends ConsumerWidget {
  const HistoryPage({
    super.key,
    required this.childId,
    this.table = '',
    this.recordId,
    this.day,
  });

  final String childId;
  final String table;
  final String? recordId;
  final Day? day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppPage(
      title: l10n.detailsHistory,
      children: [
        AsyncContent(
          value: ref.watch(detailsChildProvider(childId)),
          builder: (child) => child == null
              ? NoticeBox(title: l10n.detailsGone)
              : AsyncContent(
                  value: ref.watch(
                    _rowsProvider((
                      childId: childId,
                      table: table,
                      id: recordId,
                      day: day,
                    )),
                  ),
                  builder: (rows) =>
                      _entries(context, ref, rows, child.isPatient),
                ),
        ),
      ],
    );
  }

  Widget _entries(
    BuildContext context,
    WidgetRef ref,
    DiaryRows rows,
    bool isPatient,
  ) {
    final l10n = context.l10n;
    final zone = ref.watch(dayZoneProvider);
    final stamp = ref.watch(recordStampProvider);
    final history = RecordHistory(
      database: ref.watch(databaseProvider),
      l10n: l10n,
      context: RuleContext(zone: zone, now: ref.read(clockProvider)()),
      rows: rows,
      whoOf: (author, deviceId) {
        final name = author?.trim() ?? '';
        if (isPatient) return name.isEmpty ? l10n.detailsHistoryParent : name;
        final mine = name.isEmpty
            ? deviceId == stamp.deviceId
            : name == stamp.author?.trim();
        if (mine) return l10n.dayStatusYou;
        return name.isEmpty ? l10n.dayStatusOther : name;
      },
    );
    final entries = switch (day) {
      final day? => history.ofDay(day),
      null => history.ofRecord(table, recordId ?? ''),
    };
    if (entries.isEmpty) {
      return EmptyState(
        icon: Icons.history,
        title: l10n.detailsHistoryNone,
        body: l10n.detailsHistoryNoneBody,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Hint(l10n.detailsHistoryHint),
        const SizedBox(height: 16),
        for (final entry in entries)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CardTitle(
                  entry.fromImport
                      ? l10n.detailsHistoryImport(
                          entry.who ?? l10n.dayStatusOther,
                        )
                      : [
                          _when(context, zone.momentAt(entry.at)),
                          ?entry.who,
                        ].join(', '),
                ),
                for (final line in entry.lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(line),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  String _when(BuildContext context, Moment at) =>
      '${context.formats.fullDate(at.day)}, ${context.formats.time(at.time)}';
}
