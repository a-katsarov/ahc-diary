// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../data/repositories/children_repository.dart';
import '../../domain/models.dart';
import '../../widgets/widgets.dart';
import '../episode/save_queue.dart';
import 'detail.dart';

/// Кои подробности се показват за детето. По подразбиране нито една.
/// Изключеното поле остава в старите записи.
class DetailsSettingsPage extends ConsumerWidget {
  const DetailsSettingsPage({super.key, required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final children = ref.watch(childrenProvider);
    final child = children.value?.where((c) => c.id == childId).firstOrNull;
    return AppPage(
      title: child == null
          ? l10n.detailsTitle
          : l10n.detailsTitleFor(child.name),
      children: [
        if (children.hasValue && child == null)
          NoticeBox(title: l10n.commonLoadError)
        else
          AsyncContent(
            value: children,
            builder: (_) => _Switches(child!, key: ValueKey(childId)),
          ),
      ],
    );
  }
}

class _Switches extends ConsumerStatefulWidget {
  const _Switches(this.child, {super.key});

  final Child child;

  @override
  ConsumerState<_Switches> createState() => _SwitchesState();
}

class _SwitchesState extends ConsumerState<_Switches> with SaveQueue {
  void _set(Detail detail, bool on) {
    final repository = ref.read(childrenRepositoryProvider);
    save(() => setDetails(repository, widget.child.id, [detail], on: on));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.detailsSettingsWhy),
        const SizedBox(height: 6),
        Hint(l10n.detailsSettingsKept),
        for (final group in DetailGroup.values) ...[
          SectionTitle(l10n.detailGroup(group)),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final detail in Detail.values)
                  if (detail.group == group)
                    DetailSwitchRow(
                      title: l10n.detail(detail),
                      hint: l10n.detailHint(detail),
                      value: widget.child.shows(detail),
                      onChanged: (on) => _set(detail, on),
                    ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Включва или изключва [details]. Чете последното записано, за да не се губи
/// второ бързо докосване. Непознат код, например от по-нова версия, остава.
Future<void> setDetails(
  ChildrenRepository repository,
  String childId,
  Iterable<Detail> details, {
  required bool on,
}) async {
  final saved = (await repository.byId(childId))!.enabledDetails.toSet();
  final names = details.map((detail) => detail.name);
  on ? saved.addAll(names) : saved.removeAll(names);
  final known = Detail.values.asNameMap();
  await repository.patch(
    childId,
    ChildrenCompanion(
      enabledDetails: Value([
        for (final name in known.keys)
          if (saved.contains(name)) name,
        ...saved.where((name) => !known.containsKey(name)),
      ]),
    ),
  );
}

/// Ред с превключвател. При едър текст той слиза отдолу, за да не се
/// пречупват думите.
class DetailSwitchRow extends StatelessWidget {
  const DetailSwitchRow({
    super.key,
    required this.title,
    required this.hint,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String hint;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Text(title, style: Theme.of(context).textTheme.titleSmall);
    final below = Hint(hint);
    if (!isLargeText(context)) {
      return SwitchListTile(
        title: text,
        subtitle: below,
        value: value,
        onChanged: onChanged,
      );
    }
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              text,
              below,
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Switch(value: value, onChanged: onChanged),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
