// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/backup/backup_service.dart';
import '../../data/backup/sync_state.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';

/// Преди внасяне на пациент: съгласието на родителя.
class ConsentCard extends StatelessWidget {
  const ConsentCard({
    super.key,
    required this.value,
    required this.missing,
    required this.onChanged,
  });

  final bool value;

  /// Опитал е да внесе без потвърждение.
  final bool missing;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(l10n.doctorConsentTitle),
          Text(l10n.doctorConsentBody),
          Material(
            type: MaterialType.transparency,
            child: CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(l10n.doctorConsentCheck),
              isError: missing && !value,
              value: value,
              onChanged: (value) => onChanged(value ?? false),
            ),
          ),
          if (missing && !value)
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.doctorConsentMissing,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.of(context).danger),
              ),
            ),
        ],
      ),
    );
  }
}

/// Предупреждение за всеки пациент, за когото тук вече има по-нов архив.
List<Widget> olderArchiveNotices(
  BuildContext context,
  ImportPreview preview,
  SyncState known,
  DayZone zone,
) {
  final l10n = context.l10n;
  final formats = context.formats;
  final at = preview.file.exportedAt;
  String text(DateTime moment) {
    final local = zone.momentAt(moment);
    return '${formats.fullDate(local.day)}, ${formats.time(local.time)}';
  }

  return [
    for (final match in preview.result.children)
      if (known.exportedAt[match.mine?['id']] case final last?
          when at.millisecondsSinceEpoch < last)
        NoticeBox(
          title: l10n.doctorOlder,
          body: l10n.doctorOlderBody(
            text(at),
            '${match.mine!['name']}',
            text(DateTime.fromMillisecondsSinceEpoch(last, isUtc: true)),
          ),
        ),
  ];
}
