// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../treatment/form_fields.dart';
import 'detail.dart';
import 'observation_text.dart';
import 'quick_text.dart';
import 'ready_answers.dart';

/// Само формат: капките в 1 ml се пазят, но с тях не се смята доза.
const Measure _drops = (min: 1, max: 200, decimals: 2);

/// Попълненото за формата, капките и срока на продукт, преди да е записано.
class ProductDetailsDraft {
  ProductDetailsDraft(this._item, AppLocalizations l10n)
    : form = TextEditingController(
        text: ReadyAnswers.form.translated(l10n, _item?.form),
      ),
      drops = TextEditingController(
        text: _item?.dropsPerMl == null
            ? null
            : l10n.measureNumber(_item!.dropsPerMl!),
      ),
      expiresOn = _item?.expiresOn {
    _firstForm = form.text;
    _firstDrops = drops.text;
  }

  final PlanItem? _item;
  final TextEditingController form;
  final TextEditingController drops;
  late final String _firstForm;
  late final String _firstDrops;
  Day? expiresOn;

  void dispose() {
    form.dispose();
    drops.dispose();
  }

  /// Кислородът и мерките нямат форма, капки и срок: попълненото, преди да се
  /// смени категорията, не влиза в записа.
  static bool applies(PlanCategory? category) =>
      category != null &&
      category != PlanCategory.oxygen &&
      category != PlanCategory.measure;

  /// Непипнатото остава, както е записано, и на другия език.
  String? formFor(PlanCategory? category) => !applies(category)
      ? null
      : form.text == _firstForm
      ? _item?.form
      : textOrNull(form);

  double? dropsFor(PlanCategory? category) => !applies(category)
      ? null
      : drops.text == _firstDrops
      ? _item?.dropsPerMl
      : parseMeasure(drops.text, _drops);

  Day? expiresFor(PlanCategory? category) =>
      applies(category) ? expiresOn : null;

  /// Скрито поле не спира записа: човекът не може да го поправи.
  bool isDropsValid(Child child, PlanCategory? category) =>
      !applies(category) ||
      !showsDrops(child) ||
      textOrNull(drops) == null ||
      dropsFor(category) != null;

  bool showsForm(Child child) =>
      child.shows(Detail.form) || _item?.form != null;

  bool showsDrops(Child child) =>
      child.shows(Detail.dropsPerMl) || _item?.dropsPerMl != null;

  bool showsExpiry(Child child) =>
      child.shows(Detail.expiresOn) || _item?.expiresOn != null;

  String dropsError(AppLocalizations l10n) => l10n.detailsNumberRange(
    l10n.measureNumber(_drops.min),
    l10n.measureNumber(_drops.max),
  );

  bool get isChanged =>
      form.text != _firstForm ||
      drops.text != _firstDrops ||
      expiresOn != _item?.expiresOn;
}

/// Форма, капки в 1 ml и срок в екрана на продукт. Вижда се включеното за
/// детето и това, което вече е записано; иначе не заема място.
class ProductDetailsFields extends StatelessWidget {
  const ProductDetailsFields({
    super.key,
    required this.child,
    required this.draft,
    required this.category,
    required this.today,
    required this.checked,
    required this.onChanged,
  });

  final Child child;
  final ProductDetailsDraft draft;
  final PlanCategory category;
  final Day today;

  /// Опитан е запис: грешките се показват.
  final bool checked;
  final VoidCallback onChanged;
  @override
  Widget build(BuildContext context) {
    if (!ProductDetailsDraft.applies(category)) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (draft.showsForm(child))
          QuickTextField(
            label: l10n.detailsForm,
            controller: draft.form,
            answers: ReadyAnswers.form,
            maxLength: 60,
            onChanged: onChanged,
          ),
        if (draft.showsDrops(child))
          FormTextField(
            label: l10n.detailsDropsPerMl,
            hint: l10n.detailsDropsPerMlHint,
            controller: draft.drops,
            number: true,
            checkNumbers: false,
            maxLength: 6,
            errorText: checked && !draft.isDropsValid(child, category)
                ? draft.dropsError(l10n)
                : null,
            onChanged: (_) => onChanged(),
          ),
        if (draft.showsExpiry(child)) ...[
          PickerLabel(
            label: l10n.detailsExpiresOn,
            builder: (label) => DateField(
              label: label,
              value: draft.expiresOn,
              initial: today,
              first: Day(2000, 1, 1),
              last: today.addDays(366 * 20),
              onChanged: (day) {
                draft.expiresOn = day;
                onChanged();
              },
            ),
          ),
          Hint(l10n.detailsExpiresOnHint),
          const SizedBox(height: 8),
          if (draft.expiresOn != null)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () {
                  draft.expiresOn = null;
                  onChanged();
                },
                child: Text(l10n.dailyClear(l10n.detailsExpiresOn)),
              ),
            ),
        ],
      ],
    );
  }
}
