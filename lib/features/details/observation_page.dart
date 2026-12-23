// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../episode/save_queue.dart' show toggled;
import '../treatment/plan_text.dart' show PlanTexts;
import 'detail.dart';
import 'details_page.dart';
import 'history_link.dart';
import 'observation_list.dart';
import 'observation_text.dart';

final _observationProvider = StreamProvider.autoDispose
    .family<Observation?, String>(
      (ref, id) => ref.watch(observationsRepositoryProvider).watchById(id),
    );

/// Ново записване за едно собствено дете.
class NewObservationPage extends ConsumerWidget {
  const NewObservationPage({
    super.key,
    required this.childId,
    required this.detail,
    this.day,
  });

  final String childId;
  final Detail detail;

  /// Денят, от който е отворено.
  final Day? day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final value = ref.watch(detailsChildProvider(childId));
    return AppPage(
      title: l10n.detail(detail),
      children: [
        AsyncContent(
          value: value,
          builder: (child) => child == null || child.isPatient
              ? NoticeBox(title: l10n.commonLoadError)
              : _Form(child: child, kinds: detail.kinds, day: day),
        ),
      ],
    );
  }
}

/// Записаното: промяна и изтриване, а при пациент само четене.
class ObservationPage extends ConsumerStatefulWidget {
  const ObservationPage({super.key, required this.observationId});

  final String observationId;

  @override
  ConsumerState<ObservationPage> createState() => _ObservationPageState();
}

class _ObservationPageState extends ConsumerState<ObservationPage> {
  // При изтриване редът изчезва пръв; формата остава, докато се затвори.
  Observation? _known;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = ref.watch(_observationProvider(widget.observationId));
    final item = _known = value.value ?? _known;
    final kinds = item == null
        ? null
        : Detail.ofKind(item.kind)?.kinds ?? [item.kind];
    return AppPage(
      title: switch (item == null ? null : Detail.ofKind(item.kind)) {
        final detail? => l10n.detail(detail),
        null => l10n.detailsTitle,
      },
      children: [
        if (item == null)
          value.hasValue
              ? NoticeBox(title: l10n.detailsGone)
              : AsyncContent(
                  value: value,
                  builder: (_) => const SizedBox.shrink(),
                )
        else
          AsyncContent(
            value: ref.watch(detailsChildProvider(item.childId)),
            builder: (child) => child == null
                ? NoticeBox(title: l10n.detailsGone)
                : child.isPatient
                ? _ReadOnly(item)
                : _Form(child: child, kinds: kinds!, item: item),
          ),
      ],
    );
  }
}

class _ReadOnly extends ConsumerWidget {
  const _ReadOnly(this.item);

  final Observation item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final product = observationProduct(ref, item);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CardTitle(l10n.observationTitle(item)),
              Text(l10n.observationDetails(item, product: product)),
            ],
          ),
        ),
        HistoryLink.record(
          childId: item.childId,
          table: 'observations',
          recordId: item.id,
        ),
      ],
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.child, required this.kinds, this.item, this.day});

  final Child child;

  /// Един вид или избор между няколко, например ЕКГ и ЕЕГ.
  final List<ObservationKind> kinds;
  final Observation? item;
  final Day? day;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final _first = widget.item;
  late ObservationKind? _kind =
      _first?.kind ?? (widget.kinds.length == 1 ? widget.kinds.single : null);
  late Day? _day = _first?.day ?? widget.day;
  late ClockTime? _time = _first?.time;
  late Day? _endedOn = _first?.endedOn;
  late StateGrade? _grade = _first?.grade;
  late String? _planItemId = _first?.planItemId;
  late Answer? _anaesthesia = _first?.anaesthesia;
  late Answer? _hadComplications = _first?.hadComplications;
  late final _text = TextEditingController(text: _first?.description);
  late final _complications = TextEditingController(
    text: _first?.complications,
  );
  final _number = TextEditingController();
  late final String _firstNumber;
  late final ObservationsCompanion _initial;
  bool _started = false;
  bool _checked = false;
  bool _saving = false;
  bool _saved = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (_first?.numericValue case final value?) {
      _number.text = context.l10n.measureNumber(value);
    }
    _firstNumber = _number.text;
    _initial = _values();
  }

  @override
  void dispose() {
    _text.dispose();
    _complications.dispose();
    _number.dispose();
    super.dispose();
  }

  Measure? get _measure => widget.kinds.first.measure;
  bool get _isSymptom => widget.kinds.first == ObservationKind.symptom;
  bool get _isProcedure => widget.kinds.first == ObservationKind.procedure;
  bool get _hasTime => switch (widget.kinds.first) {
    ObservationKind.skillLost ||
    ObservationKind.skillGained ||
    ObservationKind.ecg ||
    ObservationKind.eeg => false,
    _ => true,
  };

  /// При посещение и изследване стига датата, при измерване числото.
  bool get _needsText => switch (widget.kinds.first) {
    ObservationKind.symptom ||
    ObservationKind.skillLost ||
    ObservationKind.skillGained ||
    ObservationKind.procedure ||
    ObservationKind.other => true,
    _ => false,
  };

  bool get _changed =>
      !_saved && (_number.text != _firstNumber || _values() != _initial);

  static String? _textOf(TextEditingController field) {
    final text = field.text.trim();
    return text.isEmpty ? null : text;
  }

  double? get _parsed => switch (_measure) {
    final measure? => parseMeasure(_number.text, measure),
    null => null,
  };

  ObservationsCompanion _values() => ObservationsCompanion(
    kind: Value.absentIfNull(_kind),
    day: Value.absentIfNull(_day),
    time: Value(_time),
    // Непромененото число остава, както е записано.
    numericValue: Value(
      _number.text == _firstNumber ? _first?.numericValue : _parsed,
    ),
    grade: Value(_grade),
    endedOn: Value(_endedOn),
    planItemId: Value(_planItemId),
    description: Value(_textOf(_text)),
    // Само процедурата ги показва; при друг вид биха останали невидими.
    anaesthesia: Value(_isProcedure ? _anaesthesia : null),
    hadComplications: Value(_isProcedure ? _hadComplications : null),
    complications: Value(
      _isProcedure && _hadComplications == Answer.yes
          ? _textOf(_complications)
          : null,
    ),
  );

  /// Непипната дата остава: на друго място може да е била вече дошла.
  String? _dayError(AppLocalizations l10n) => switch (_day) {
    null => l10n.detailsDayMissing,
    final day when day != _first?.day && day > ref.read(todayProvider) =>
      l10n.detailsDayAhead,
    _ => null,
  };

  /// Час, който днес още не е дошъл.
  String? _timeError(AppLocalizations l10n) {
    final (day, time) = (_day, _time);
    if (day == null || time == null) return null;
    // Записаното в друга часова зона не се оспорва.
    if (day == _first?.day && time == _first?.time) return null;
    final now = ref.read(dayZoneProvider).momentAt(ref.read(clockProvider)());
    return day == now.day && time.compareTo(now.time) > 0
        ? l10n.detailsTimeAhead
        : null;
  }

  String? _endError(AppLocalizations l10n) {
    final (day, end) = (_day, _endedOn);
    return day != null && end != null && end < day
        ? l10n.detailsEndBeforeStart
        : null;
  }

  String? _textError(AppLocalizations l10n) =>
      _needsText && _textOf(_text) == null ? l10n.detailsTextMissing : null;

  String? _numberError(AppLocalizations l10n) {
    final measure = _measure;
    if (measure == null || _parsed != null) return null;
    final unit = l10n.unitOf(widget.kinds.first);
    return l10n.detailsNumberRange(
      l10n.measureNumber(measure.min),
      '${l10n.measureNumber(measure.max)}\u00A0$unit',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    String? shown(String? error) => _checked ? error : null;
    return PopScope(
      canPop: !_changed,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        final leave = await confirm(
          context,
          title: l10n.childDiscardTitle,
          body: l10n.childDiscardBody,
          confirmLabel: l10n.childDiscardLeave,
          cancelLabel: l10n.childDiscardStay,
        );
        if (leave) navigator.pop();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Hint(l10n.detailsForChild(widget.child.name)),
          const SizedBox(height: 14),
          if (widget.kinds.length > 1) ...[
            SegmentedChoice<ObservationKind>(
              label: l10n.detailsKind,
              values: widget.kinds,
              labelOf: l10n.observationKind,
              selected: _kind,
              onChanged: (kind) => setState(() => _kind = kind),
            ),
            if (_checked && _kind == null) _Error(l10n.detailsKindMissing),
            const SizedBox(height: 16),
          ],
          if (_measure case final measure?)
            _field(
              _number,
              // Мярката се вижда и докато полето е празно.
              label:
                  '${l10n.observationKind(widget.kinds.first)}, '
                  '${l10n.unitOf(widget.kinds.first)}',
              error: shown(_numberError(l10n)),
              keyboard: TextInputType.numberWithOptions(
                decimal: measure.decimals > 0,
              ),
              maxLength: 8,
            )
          else
            _field(
              _text,
              label: _textLabel(l10n),
              helper: _needsText ? null : l10n.detailsOptional,
              error: shown(_textError(l10n)),
              maxLength: 1000,
              lines: 5,
            ),
          _when(l10n, today, shown),
          if (_isSymptom) ..._symptom(l10n, today),
          if (_isProcedure) ..._procedure(l10n),
          if (_measure != null)
            _field(
              _text,
              label: l10n.detailsNote,
              helper: l10n.detailsOptional,
              maxLength: 1000,
              lines: 5,
            ),
          const SizedBox(height: 4),
          PrimaryButton(
            label: l10n.commonSave,
            onPressed: _saving || _saved ? null : _save,
          ),
          if (_first case final item?) ...[
            HistoryLink.record(
              childId: item.childId,
              table: 'observations',
              recordId: item.id,
            ),
            SecondaryButton(
              label: l10n.commonDelete,
              danger: true,
              onPressed: _saving || _saved ? null : _delete,
            ),
          ],
        ],
      ),
    );
  }

  String _textLabel(AppLocalizations l10n) => switch (widget.kinds.first) {
    ObservationKind.symptom => l10n.detailsSymptomWhat,
    ObservationKind.skillLost ||
    ObservationKind.skillGained => l10n.detailsSkillWhat,
    ObservationKind.procedure => l10n.detailsProcedureWhat,
    ObservationKind.visit => l10n.detailsVisitWhat,
    ObservationKind.ecg || ObservationKind.eeg => l10n.detailsTestResult,
    _ => l10n.detailsNote,
  };

  Widget _field(
    TextEditingController controller, {
    required String label,
    required int maxLength,
    String? helper,
    String? error,
    TextInputType? keyboard,
    int lines = 1,
  }) {
    // Дългият надпис при едър текст не се събира на един ред в полето.
    final above = isLargeText(context) || label.length > 28;
    final field = TextField(
      controller: controller,
      minLines: 1,
      maxLines: lines,
      maxLength: maxLength,
      keyboardType: keyboard,
      textCapitalization: TextCapitalization.sentences,
      // Здравният текст не се подава на речника на клавиатурата.
      enableIMEPersonalizedLearning: false,
      decoration: InputDecoration(
        labelText: above ? null : label,
        helperText: helper,
        errorText: error,
        errorMaxLines: 4,
        counterText: '',
      ),
      onChanged: (_) => setState(() {}),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: above
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExcludeSemantics(child: Text(label)),
                const SizedBox(height: 6),
                Semantics(label: label, child: field),
              ],
            )
          : field,
    );
  }

  /// Нищо не е избрано предварително; „Днес“ и „Сега“ са с едно докосване.
  Widget _when(
    AppLocalizations l10n,
    Day today,
    String? Function(String?) shown,
  ) {
    final yesterday = today.addDays(-1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChipWrap(
          children: [
            ChoicePill(
              label: l10n.detailsToday,
              selected: _day == today,
              onTap: () => setState(() => _day = today),
            ),
            ChoicePill(
              label: l10n.detailsYesterday,
              selected: _day == yesterday,
              onTap: () => setState(() => _day = yesterday),
            ),
            if (_hasTime)
              ChoicePill(
                label: l10n.detailsNow,
                icon: Icons.schedule,
                selected: false,
                onTap: () => setState(() {
                  final now = ref
                      .read(dayZoneProvider)
                      .momentAt(ref.read(clockProvider)());
                  _day = now.day;
                  _time = now.time;
                }),
              ),
          ],
        ),
        const SizedBox(height: 16),
        DateField(
          label: _isSymptom ? l10n.detailsSince : l10n.commonDate,
          value: _day,
          first: _earliest(_day),
          last: today,
          errorText: shown(_dayError(l10n)),
          onChanged: (day) => setState(() => _day = day),
        ),
        if (_hasTime) ...[
          TimeField(
            label: l10n.commonTime,
            value: _time,
            errorText: shown(_timeError(l10n)),
            onChanged: (time) => setState(() => _time = time),
          ),
          if (_time == null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Hint(l10n.detailsTimeOptional),
            )
          else
            _clear(l10n.commonTime, () => setState(() => _time = null)),
        ],
      ],
    );
  }

  /// От раждането насам, но вече записана по-ранна дата не пречи.
  Day _earliest(Day? value) {
    final birth = widget.child.birthDate;
    return value != null && value < birth ? value : birth;
  }

  Widget _clear(String what, VoidCallback onPressed) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextButton(
        onPressed: onPressed,
        child: Text(context.l10n.dailyClear(what)),
      ),
    ),
  );

  List<Widget> _symptom(AppLocalizations l10n, Day today) {
    final all = ref.watch(planItemsProvider(widget.child.id)).value ?? const [];
    bool stopped(PlanItem item) =>
        item.endedOn != null && item.endedOn! <= today;
    final products = [
      ...all.where((item) => !stopped(item)),
      ...all.where(stopped),
    ];
    return [
      DateField(
        label: l10n.detailsUntil,
        value: _endedOn,
        first: _earliest(_day),
        last: today,
        errorText: _endError(l10n),
        onChanged: (day) => setState(() => _endedOn = day),
      ),
      if (_endedOn == null)
        Hint(l10n.detailsUntilHint)
      else
        _clear(l10n.detailsUntil, () => setState(() => _endedOn = null)),
      SectionTitle(l10n.detailsHowStrongTitle),
      SegmentedChoice<StateGrade>(
        label: l10n.detailsHowStrongTitle,
        values: const [StateGrade.mild, StateGrade.moderate, StateGrade.severe],
        labelOf: l10n.stateGrade,
        selected: _grade,
        onChanged: (grade) => setState(() => _grade = toggled(_grade, grade)),
      ),
      if (products.isNotEmpty) ...[
        SectionTitle(l10n.detailsProduct, hint: l10n.detailsProductHint),
        ChipWrap(
          children: [
            for (final item in products)
              ChoicePill(
                label: _productLabel(l10n, item, all, stopped(item)),
                selected: _planItemId == item.id,
                onTap: () =>
                    setState(() => _planItemId = toggled(_planItemId, item.id)),
              ),
          ],
        ),
      ],
      const SizedBox(height: 20),
    ];
  }

  /// Два продукта с едно име се различават по началото си.
  String _productLabel(
    AppLocalizations l10n,
    PlanItem item,
    List<PlanItem> all,
    bool stopped,
  ) {
    String nameOf(PlanItem item) => l10n.planName(item);
    final same = all.where((other) => nameOf(other) == nameOf(item)).length > 1;
    final since = item.startedOn;
    final name = same && since != null
        ? l10n.detailsProductSince(
            nameOf(item),
            context.formats.fullDate(since),
          )
        : nameOf(item);
    return stopped ? l10n.detailsProductStopped(name) : name;
  }

  List<Widget> _procedure(AppLocalizations l10n) => [
    SectionTitle(l10n.detailsAnaesthesia, first: true),
    SegmentedChoice<Answer>(
      label: l10n.detailsAnaesthesia,
      values: const [Answer.yes, Answer.no, Answer.unknown],
      labelOf: l10n.answer,
      selected: _anaesthesia,
      onChanged: (value) =>
          setState(() => _anaesthesia = toggled(_anaesthesia, value)),
    ),
    SectionTitle(l10n.detailsComplications),
    SegmentedChoice<Answer>(
      label: l10n.detailsComplications,
      values: const [Answer.yes, Answer.no, Answer.unknown],
      labelOf: l10n.answer,
      selected: _hadComplications,
      onChanged: (value) =>
          setState(() => _hadComplications = toggled(_hadComplications, value)),
    ),
    const SizedBox(height: 16),
    if (_hadComplications == Answer.yes)
      _field(
        _complications,
        label: l10n.detailsComplicationsWhat,
        helper: l10n.detailsOptional,
        maxLength: 1000,
        lines: 5,
      ),
  ];

  Future<void> _save() async {
    final l10n = context.l10n;
    setState(() => _checked = true);
    final errors = [
      if (_kind == null) l10n.detailsKindMissing,
      ?_numberError(l10n),
      ?_textError(l10n),
      ?_dayError(l10n),
      ?_timeError(l10n),
      ?_endError(l10n),
    ];
    if (errors.isNotEmpty) {
      // Полето може да е извън екрана.
      showMessage(context, errors.first);
      return;
    }
    setState(() => _saving = true);
    final repository = ref.read(observationsRepositoryProvider);
    final values = _values();
    await _finish(l10n.detailsSaved, () async {
      if (_first case final item?) {
        await repository.patch(item.id, values);
        return () => repository.patch(item.id, _initial);
      }
      final id = await repository.add(
        values.copyWith(childId: Value(widget.child.id)),
      );
      return () => repository.remove(id);
    });
  }

  Future<void> _delete() async {
    setState(() => _saving = true);
    final repository = ref.read(observationsRepositoryProvider);
    final id = _first!.id;
    await _finish(context.l10n.detailsDeleted, () async {
      await repository.remove(id);
      return () => repository.restore(id);
    });
  }

  /// Записва, казва го с „Отмени“ и затваря. При неуспех формата остава.
  Future<void> _finish(
    String message,
    Future<Future<void> Function()> Function() action,
  ) async {
    final Future<void> Function() undo;
    try {
      undo = await action();
    } on Object {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, context.l10n.commonSaveError);
      return;
    }
    if (!mounted) return;
    showMessage(context, message, onUndo: undo);
    final navigator = Navigator.of(context);
    // Първо се разрешава излизането, после се затваря.
    setState(() => _saved = true);
    WidgetsBinding.instance.addPostFrameCallback((_) => navigator.pop());
  }
}

class _Error extends StatelessWidget {
  const _Error(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: Theme.of(context).colorScheme.error),
    ),
  );
}
