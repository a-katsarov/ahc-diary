// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../setup/setup_routes.dart';
import '../setup/setup_state.dart';
import '../today/today_routes.dart';
import 'child_deletion.dart';
import 'delete_child_section.dart';

/// Добавяне и промяна на дете. Без [childId] е за ново.
class ChildPage extends ConsumerStatefulWidget {
  const ChildPage({super.key, this.childId});

  final String? childId;

  @override
  ConsumerState<ChildPage> createState() => _ChildPageState();
}

class _ChildPageState extends ConsumerState<ChildPage> {
  // При изтриване редът изчезва пръв; формата остава, докато екранът се
  // затвори, вместо да мигне съобщение за грешка.
  Child? _known;

  @override
  Widget build(BuildContext context) {
    final childId = widget.childId;
    final l10n = context.l10n;
    final children = ref.watch(childrenProvider);
    final child = _known =
        children.value?.where((c) => c.id == childId).firstOrNull ?? _known;
    return AppPage(
      title: childId == null ? l10n.childAddTitle : l10n.childEditTitle,
      children: [
        if (childId != null && children.hasValue && child == null)
          NoticeBox(title: l10n.commonLoadError)
        else
          AsyncContent(
            value: children,
            builder: (all) => _ChildForm(child: child, position: all.length),
          ),
      ],
    );
  }
}

class _ChildForm extends ConsumerStatefulWidget {
  const _ChildForm({required this.child, required this.position});

  final Child? child;

  /// Кое поред е новото дете: определя цвета му.
  final int position;

  @override
  ConsumerState<_ChildForm> createState() => _ChildFormState();
}

class _ChildFormState extends ConsumerState<_ChildForm> {
  late final _name = TextEditingController(text: widget.child?.name);
  late final _variant = TextEditingController(text: widget.child?.variant);
  late Day? _birthDate = widget.child?.birthDate;
  bool _birthDateTouched = false;
  bool _checked = false;
  bool _saving = false;
  bool _saved = false;

  @override
  void dispose() {
    _name.dispose();
    _variant.dispose();
    super.dispose();
  }

  bool get _changed =>
      !_saved &&
      (_name.text.trim() != (widget.child?.name ?? '') ||
          _variant.text.trim() != (widget.child?.variant ?? '') ||
          // И непълната дата е написана от човека.
          _birthDate != widget.child?.birthDate ||
          _birthDateTouched && _birthDate == null);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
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
          if (_isFirst) SetupProgressLine(step: 1, total: firstSetupLength),
          const SizedBox(height: 8),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            maxLength: 60,
            // Името не се подава на речника на клавиатурата.
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: l10n.childName,
              counterText: '',
              errorText: _checked && _name.text.trim().isEmpty
                  ? l10n.childNameMissing
                  : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          BirthDateField(
            value: _birthDate,
            today: today,
            isChecked: _checked,
            onChanged: (day) => setState(() {
              _birthDate = day;
              _birthDateTouched = true;
            }),
          ),
          TextField(
            controller: _variant,
            maxLength: 200,
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            autocorrect: false,
            decoration: InputDecoration(
              // При 200 % текст надписът се смалява с малко, вместо да се отреже.
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.childVariant),
              ),
              helperText: l10n.childVariantOptional,
              hintText: l10n.childVariantExample,
              counterText: '',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Hint(l10n.childFormHint),
          const SizedBox(height: 20),
          if (_isFirst) ...[
            Hint(l10n.setupProfileHint),
            const SizedBox(height: 12),
          ],
          PrimaryButton(
            label: _isFirst ? l10n.setupSaveContinue : l10n.commonSave,
            onPressed: _saving ? null : () => _save(setup: _isFirst),
          ),
          if (widget.child case final child?)
            // Незаписаното във формата би се загубило.
            SecondaryButton(
              label: l10n.setupStart,
              onPressed: _changed || _saving ? null : () => _setUp(child.id),
            )
          else if (!_isFirst)
            SecondaryButton(
              label: l10n.setupSaveStart,
              onPressed: _saving ? null : () => _save(setup: true),
            ),
          Hint(l10n.childPrivacy),
          if (widget.child case final child?) ...[
            const SizedBox(height: 28),
            DeleteChildSection(
              child: child,
              onDeleted: () => setState(() => _saved = true),
            ),
          ],
        ],
      ),
    );
  }

  /// Първият профил на този телефон: стъпка 1 от началната настройка. Решава
  /// се при отварянето: след записа профилът вече не е нула поред.
  late final _isFirst = widget.child == null && widget.position == 0;

  Future<void> _setUp(String childId) async {
    final router = GoRouter.of(context);
    // Отворената вече настройка остава на стъпката си.
    if (!ref.read(setupProvider).containsKey(childId)) {
      final only = (ref.read(childrenProvider).value ?? const []).length < 2;
      try {
        await ref.read(setupProvider.notifier).start(childId, whole: only);
      } on Object {
        if (mounted) showMessage(context, context.l10n.commonSaveError);
        return;
      }
    }
    await openSetup(router, childId);
  }

  Future<void> _save({required bool setup}) async {
    final name = _name.text.trim();
    final variant = _variant.text.trim();
    final birthDate = _birthDate;
    setState(() => _checked = true);
    if (name.isEmpty || birthDate == null) return;
    setState(() => _saving = true);
    final repository = ref.read(childrenRepositoryProvider);
    final settings = ref.read(settingsProvider.notifier);
    final setups = ref.read(setupProvider.notifier);
    final navigator = Navigator.of(context);
    final router = GoRouter.of(context);
    final previousChild = ref.read(settingsProvider).activeChildId;
    final deletion = ref.read(childDeletionProvider);
    final hasRecords = context.l10n.childUndoHasRecords;
    String? addedId;
    final Future<void> Function() undo;
    final values = ChildrenCompanion(
      name: Value(name),
      birthDate: Value(birthDate),
      variant: Value(variant.isEmpty ? null : variant),
    );
    try {
      if (widget.child case final child?) {
        await repository.patch(child.id, values);
        undo = () => repository.patch(
          child.id,
          ChildrenCompanion(
            name: Value(child.name),
            birthDate: Value(child.birthDate),
            variant: Value(child.variant),
          ),
        );
      } else {
        final id = await repository.add(
          values.copyWith(avatarColor: Value(widget.position)),
        );
        addedId = id;
        try {
          await settings.setActiveChild(id);
        } on Object {
          // Детето е записано; повторно „Запази“ би го добавило втори път.
        }
        if (setup) {
          try {
            await setups.start(id, whole: _isFirst);
          } on Object {
            // Профилът е записан; настройката има и от екрана му.
          }
        }
        undo = () async {
          final removed = await deletion.discardNew(
            id,
            previous: previousChild,
          );
          if (!removed) throw UndoRefused(hasRecords);
        };
      }
    } on Object {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, context.l10n.commonSaveError);
      return;
    }
    if (!mounted) return;
    final added = addedId != null;
    if (added && setup) {
      setState(() => _saved = true);
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => openSetup(router, addedId!),
      );
      return;
    }
    showMessage(
      context,
      added ? context.l10n.childAdded : context.l10n.childSaved,
      onUndo: undo,
      // При първия запис „Отмени“ вече няма какво да върне.
      closeWhen: switch (addedId) {
        final id? =>
          repository.watchHasRecords(id).firstWhere((found) => found),
        null => null,
      },
    );
    // Първо се разрешава излизането, после се затваря.
    setState(() => _saved = true);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => added ? router.go(TodayRoutes.today) : navigator.pop(),
    );
  }
}
