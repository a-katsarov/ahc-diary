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
import '../../domain/models.dart';
import '../../widgets/widgets.dart';
import '../episode/autosave_field.dart';
import '../episode/save_queue.dart';
import '../treatment/form_fields.dart' show PickerLabel;
import 'detail.dart';
import 'ready_answers.dart';

/// След спрян кислород: защо е спрян по-рано и какво е забелязано после.
/// Записва се само, като останалото в пристъпа.
class OxygenAfterFields extends ConsumerStatefulWidget {
  const OxygenAfterFields({
    super.key,
    required this.child,
    required this.given,
  });

  final Child child;
  final AidGiven given;

  @override
  ConsumerState<OxygenAfterFields> createState() => _OxygenAfterFieldsState();
}

class _OxygenAfterFieldsState extends ConsumerState<OxygenAfterFields>
    with SaveQueue {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final given = widget.given;
    final shown =
        widget.child.shows(Detail.oxygenAfter) ||
        given.stopReason != null ||
        given.afterEffects != null;
    // Докато тече, още няма какво да се пита; пациентът е само за четене.
    if (!shown || given.endedAt == null || widget.child.isPatient) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        _Field(
          label: l10n.detailsOxygenStop,
          hint: l10n.detailsOxygenStopHint,
          answers: ReadyAnswers.oxygenStop,
          value: given.stopReason,
          onSave: _saver(
            (text) => AidGivenTableCompanion(stopReason: Value(text)),
          ),
          onAnswer: (index) => _toggle(
            index,
            ReadyAnswers.oxygenStop,
            (saved) => saved.stopReason,
            (text) => AidGivenTableCompanion(stopReason: Value(text)),
          ),
        ),
        _Field(
          label: l10n.detailsOxygenAfter,
          answers: ReadyAnswers.oxygenAfter,
          value: given.afterEffects,
          onSave: _saver(
            (text) => AidGivenTableCompanion(afterEffects: Value(text)),
          ),
          onAnswer: (index) => _toggle(
            index,
            ReadyAnswers.oxygenAfter,
            (saved) => saved.afterEffects,
            (text) => AidGivenTableCompanion(afterEffects: Value(text)),
          ),
        ),
      ],
    );
  }

  /// Без `ref`: вика се и при затваряне на екрана.
  Future<void> Function(String?) _saver(
    AidGivenTableCompanion Function(String?) change,
  ) {
    final aid = ref.read(episodesRepositoryProvider).aid;
    final id = widget.given.id;
    return (text) => aid.patch(id, change(text));
  }

  void _toggle(
    int index,
    ReadyAnswers answers,
    String? Function(AidGiven saved) read,
    AidGivenTableCompanion Function(String?) change,
  ) {
    final l10n = context.l10n;
    final aid = ref.read(episodesRepositoryProvider).aid;
    final id = widget.given.id;
    save(() async {
      final saved = await aid.byId(id);
      if (saved == null) return;
      await aid.patch(id, change(answers.toggled(l10n, read(saved), index)));
    });
  }
}

/// Поле, което се пази само, с готови отговори под него.
class _Field extends StatefulWidget {
  const _Field({
    required this.label,
    required this.answers,
    required this.value,
    required this.onSave,
    required this.onAnswer,
    this.hint,
  });

  final String label;
  final String? hint;
  final ReadyAnswers answers;
  final String? value;
  final Future<void> Function(String?) onSave;
  final ValueChanged<int> onAnswer;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  /// Последното, което самото поле е записало.
  late String? _written = widget.value;

  /// Нов, когато стойността идва отвън: тогава полето я показва наново.
  var _key = GlobalKey<AutosaveFieldState>();

  @override
  void didUpdateWidget(_Field old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value && widget.value != _written) {
      _written = widget.value;
      _key = GlobalKey();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PickerLabel(
          label: widget.label,
          builder: (label) => AutosaveField(
            key: _key,
            label: label,
            hint: widget.hint,
            initial: widget.answers.translated(l10n, widget.value),
            onSave: (text) {
              _written = text;
              return widget.onSave(text);
            },
          ),
        ),
        ChipWrap(
          children: [
            for (final (index, answer) in widget.answers.on(l10n).indexed)
              ChoicePill(
                label: answer,
                selected: widget.answers.isIn(widget.value, index),
                onTap: () {
                  // Написаното преди докосването не се губи.
                  _key.currentState?.flush();
                  widget.onAnswer(index);
                },
              ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

/// Напомняне за безопасност при настройката на кислород, с източника. Не
/// казва дебит и време: те са от лекаря.
class OxygenSafetyCard extends StatelessWidget {
  const OxygenSafetyCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(l10n.detailsOxygenSafety),
          for (final line in [
            l10n.detailsOxygenSafetySmoking,
            l10n.detailsOxygenSafetyDistance,
            l10n.detailsOxygenSafetyGrease,
            l10n.detailsOxygenSafetyAlarm,
            l10n.detailsOxygenSafetyCylinder,
            l10n.detailsOxygenSafetyChildren,
          ])
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ExcludeSemantics(child: Text('•  ')),
                    Expanded(child: Text(line)),
                  ],
                ),
              ),
            ),
          Hint(l10n.detailsOxygenSafetySource),
        ],
      ),
    );
  }
}
