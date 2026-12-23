// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../widgets/widgets.dart';
import '../episode/save_queue.dart';

/// Кои фактори се предлагат за детето. Скритият фактор остава в старите
/// записи и в справките.
class FactorsPage extends ConsumerWidget {
  const FactorsPage({super.key, required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final children = ref.watch(childrenProvider);
    final child = children.value?.where((c) => c.id == childId).firstOrNull;
    return AppPage(
      title: child == null
          ? l10n.settingsFactors
          : l10n.settingsFactorsTitle(child.name),
      children: [
        if (children.hasValue && child == null)
          NoticeBox(title: l10n.commonLoadError)
        else
          AsyncContent(
            value: children,
            builder: (_) => AsyncContent(
              value: ref.watch(exposuresProvider(childId)),
              builder: (exposures) => _Factors(
                key: ValueKey(childId),
                child: child!,
                used: {for (final e in exposures) e.factor},
              ),
            ),
          ),
      ],
    );
  }
}

class _Factors extends ConsumerStatefulWidget {
  const _Factors({super.key, required this.child, required this.used});

  final Child child;

  /// Отбелязваните досега: скрит собствен фактор може да се върне.
  final Set<String> used;

  @override
  ConsumerState<_Factors> createState() => _FactorsState();
}

class _FactorsState extends ConsumerState<_Factors> with SaveQueue {
  final _name = TextEditingController();

  /// Показаните на този екран, за да не изчезва току-що скритият.
  final _seen = <String>{};

  static const _maxLength = 40;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  static List<String> _selectedOf(Child child) =>
      child.selectedFactors ?? [for (final f in Factor.defaults) f.name];

  /// Чете последното записано, за да не се губи второ бързо докосване.
  Future<bool> _change(void Function(Set<String> selected) edit) {
    final repository = ref.read(childrenRepositoryProvider);
    final id = widget.child.id;
    return save(() async {
      final child = await repository.byId(id);
      if (child == null) return;
      final selected = {..._selectedOf(child)};
      edit(selected);
      await repository.patch(
        id,
        ChildrenCompanion(
          selectedFactors: Value([
            for (final factor in Factor.values)
              if (selected.contains(factor.name)) factor.name,
            ...selected.where((code) => code.startsWith(customFactorPrefix)),
          ]),
        ),
      );
    });
  }

  Future<void> _add(List<String> known) async {
    final l10n = context.l10n;
    final text = _name.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (text.isEmpty) return;
    // Същият фактор с други букви не бива да се брои отделно.
    final code =
        known
            .where(
              (c) => l10n.factorCode(c).toLowerCase() == text.toLowerCase(),
            )
            .firstOrNull ??
        '$customFactorPrefix$text';
    if (await _change((selected) => selected.add(code)) && mounted) {
      _name.clear();
      FocusScope.of(context).unfocus();
      showMessage(context, l10n.settingsFactorAdded(l10n.factorCode(code)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selected = _selectedOf(widget.child).toSet();
    _seen.addAll(
      [
        ...selected,
        ...widget.used,
      ].where((code) => code.startsWith(customFactorPrefix)),
    );
    final builtIn = [for (final factor in Factor.values) factor.name];
    final own = _seen.toList();
    Widget pill(String code) => ChoicePill(
      label: l10n.factorCode(code),
      icon: Factor.values.asNameMap()[code]?.icon,
      selected: selected.contains(code),
      onTap: () => _change(
        (saved) =>
            selected.contains(code) ? saved.remove(code) : saved.add(code),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Hint(l10n.settingsFactorsPageHint),
        const SizedBox(height: 16),
        ChipWrap(children: [for (final code in builtIn) pill(code)]),
        SectionTitle(l10n.settingsFactorsOwn),
        if (own.isNotEmpty) ...[
          ChipWrap(children: [for (final code in own) pill(code)]),
          const SizedBox(height: 16),
        ],
        TextField(
          controller: _name,
          maxLength: _maxLength,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(labelText: l10n.settingsFactorName),
          onSubmitted: (_) => _add([...builtIn, ...own]),
        ),
        const SizedBox(height: 8),
        SecondaryButton(
          label: l10n.settingsFactorAdd,
          icon: Icons.add,
          onPressed: () => _add([...builtIn, ...own]),
        ),
        Hint(l10n.settingsFactorsKept),
      ],
    );
  }
}
