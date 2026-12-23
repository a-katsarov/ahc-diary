// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/backup/archive_content.dart';
import '../../data/backup/archive_owner.dart';
import '../../data/backup/backup_failure.dart';
import '../../data/backup/backup_service.dart';
import '../../data/backup/diary_rows.dart' as rows;
import '../../data/backup/diary_rows.dart' hide Row;
import '../../data/backup/file_exchange.dart';
import '../../data/backup/merge.dart';
import '../../data/backup/patient_doubts.dart';
import '../../data/backup/sync_state.dart';
import '../../data/backup/undo_store.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../children/child_deletion.dart';
import '../../data/device/reminder_settings.dart';
import '../doctor/consent_card.dart';
import '../doctor/doctor_routes.dart';
import '../doctor/patient_data.dart';
import '../emergency/emergency_number.dart';
import '../today/today_routes.dart';
import '../video/archive_choice.dart';
import '../video/video_providers.dart';
import 'backup_labels.dart';
import 'backup_providers.dart';
import 'record_text.dart';

/// Внасяне на архив: файл, парола, преглед и чак тогава запис.
class ImportPage extends ConsumerStatefulWidget {
  const ImportPage({super.key, this.asPatient = false, this.opened});

  /// Режим за лекар: детето влиза при пациентите, само за четене. Без него
  /// за непознато дете се пита чие е.
  final bool asPatient;

  /// Файл, отворен от поща или чат. Без него родителят избира сам.
  final Future<IncomingFile> Function()? opened;

  @override
  ConsumerState<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends ConsumerState<ImportPage> {
  final _password = TextEditingController();
  late final FileExchange _exchange;
  IncomingFile? _file;
  ArchiveContent? _content;
  ImportPreview? _preview;
  var _answers = const MergeAnswers();

  /// Архивът е на пациент: така е познат или така е отговорено.
  bool _ofPatient = false;
  bool get _asPatient => widget.asPatient || _ofPatient;
  var _hidden = true;
  var _working = false;
  String? _error;

  /// Броят на внесеното; тогава се показва само резултатът.
  int? _imported;

  /// Видеа, които не са станали при последното внасяне.
  int _failedVideos = 0;
  bool _withVideos = false;

  /// Какво не е станало след внесените записи.
  Set<ImportTrouble> _trouble = const {};

  /// Изтрито е дете: внасянето вече не може да се отмени.
  bool _final = false;

  /// Изборът за настройките от файла; без избор важи предложението.
  final _settings = <String, bool>{};

  /// Кога лекарят е потвърдил съгласието за избрания файл.
  DateTime? _consentedAt;
  bool _consentMissing = false;

  @override
  void initState() {
    super.initState();
    _exchange = ref.read(fileExchangeProvider);
    if (widget.opened case final opened?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_take(opened));
      });
    }
  }

  @override
  void dispose() {
    unawaited(_exchange.clearPicked());
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      // Докато се записва, „Назад“ би скрило какво е станало.
      canPop: !_working,
      child: AppPage(
        title: _asPatient ? l10n.doctorImport : l10n.backupImportTitle,
        children: [
          if (_error case final error?)
            Semantics(liveRegion: true, child: NoticeBox(title: error)),
          if (_working)
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: LinearProgressIndicator(),
            ),
          ...switch ((_imported, _preview, _content, _file)) {
            (final count?, _, _, _) => _doneCards(count),
            (_, final preview?, _, _) => _previewCards(preview),
            (_, _, final content?, final file?) => _ownerCards(content, file),
            (_, _, _, final file?) => _passwordCards(file),
            _ => _startCards(),
          },
        ],
      ),
    );
  }

  // ------------------------------------------------------------- стъпки

  List<Widget> _startCards() {
    final l10n = context.l10n;
    return [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CardTitle(
              _asPatient ? l10n.doctorImportStart : l10n.backupImportStart,
              icon: Icons.download_outlined,
              tone: BadgeTone.leaf,
            ),
            Text(l10n.backupImportStartBody),
            const SizedBox(height: 16),
            PrimaryButton(
              label: l10n.backupImportPick,
              onPressed: _working ? null : _pick,
            ),
          ],
        ),
      ),
      Hint(l10n.backupImportSafe),
      const SizedBox(height: 16),
      if (ref.watch(importUndoProvider).value case final undo?)
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardTitle(l10n.backupUndoTitle),
              Text(_archiveTitle(undo.author, undo.importedAt)),
              const SizedBox(height: 12),
              SecondaryButton(
                label: l10n.backupUndo,
                onPressed: _working ? null : () => _undo(undo),
              ),
            ],
          ),
        ),
    ];
  }

  List<Widget> _passwordCards(IncomingFile file) {
    final l10n = context.l10n;
    return [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CardTitle(l10n.backupImportFile(file.name)),
            Text(l10n.backupImportPassword),
            const SizedBox(height: 8),
            TextField(
              controller: _password,
              obscureText: _hidden,
              autocorrect: false,
              enableSuggestions: false,
              enableIMEPersonalizedLearning: false,
              decoration: InputDecoration(
                labelText: l10n.backupPasswordField,
                helperText: l10n.backupImportPasswordHint,
                helperMaxLines: 3,
                suffixIcon: IconButton(
                  tooltip: _hidden
                      ? l10n.backupPasswordShow
                      : l10n.backupPasswordHide,
                  icon: Icon(
                    _hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () => setState(() => _hidden = !_hidden),
                ),
              ),
              onSubmitted: (_) => _open(),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: l10n.backupImportOpen,
              onPressed: _working ? null : _open,
            ),
            SecondaryButton(
              label: l10n.backupImportOther,
              onPressed: _working ? null : _restart,
            ),
          ],
        ),
      ),
      Hint(l10n.backupImportSafe),
    ];
  }

  /// Непознато дете: своето и пациентът влизат на различно място.
  List<Widget> _ownerCards(ArchiveContent content, IncomingFile file) {
    final l10n = context.l10n;
    return [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CardTitle(l10n.settingsArchiveWhose),
            Text(l10n.backupImportFile(file.name)),
            for (final child in content.rows[childrenTable]!.values)
              _CountRow(l10n.backupColChild, '${child['name']}'),
            const SizedBox(height: 12),
            Hint(l10n.doctorArchiveWhoseHint),
            const SizedBox(height: 16),
            PrimaryButton(
              label: l10n.settingsArchiveOwn,
              onPressed: _working ? null : () => _answerOwner(false),
            ),
            SecondaryButton(
              label: l10n.settingsArchivePatient,
              onPressed: _working ? null : () => _answerOwner(true),
            ),
            SecondaryButton(
              label: l10n.commonCancel,
              onPressed: _working ? null : _restart,
            ),
          ],
        ),
      ),
      Hint(l10n.backupImportSafe),
    ];
  }

  List<Widget> _previewCards(ImportPreview preview) {
    final l10n = context.l10n;
    final result = preview.result;
    final text = _recordText(preview);
    final unanswered = _unanswered(preview);
    final undecided =
        result.duplicates.any(
          (pair) => !_answers.sameEpisode.containsKey(pair),
        ) ||
        result.joins.values.any(
          (join) => join.fields.any(
            (clash) => !_answers.fields.containsKey(clash.key),
          ),
        );
    final total = result.total;
    final author = preview.file.author ?? l10n.backupInFile;
    final asPatient = _asPatient;
    final deletes = _answers.deletedChildren.isNotEmpty;
    final canImport =
        unanswered ||
        !result.isEmpty ||
        asPatient ||
        _withVideos ||
        deletes ||
        _chosenSettings(preview).isNotEmpty;
    return [
      if (asPatient)
        ...olderArchiveNotices(
          context,
          preview,
          SyncState.read(ref.read(settingsStoreProvider)),
          ref.read(dayZoneProvider),
        ),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CardTitle(
              _archiveTitle(preview.file.author, preview.file.exportedAt),
            ),
            for (final match in result.children)
              _CountRow(
                l10n.backupColChild,
                match.recognized && match.mine != null
                    ? l10n.backupChildKnown('${match.mine!['name']}')
                    : '${match.theirs['name']}',
              ),
            _CountRow(l10n.backupCountNew, '${result.added}'),
            _CountRow(l10n.backupCountSame, '${result.unchanged}'),
            _CountRow(
              asPatient ? l10n.doctorCountUpdated : l10n.backupCountUpdated,
              '${result.updated.length}',
            ),
            _CountRow(
              asPatient ? l10n.doctorCountDeleted : l10n.backupCountDeleted,
              '${result.deleted.length}',
            ),
            if (!asPatient) ...[
              _CountRow(
                l10n.backupCountConflicts,
                '${result.conflicts.length}',
              ),
              _CountRow(
                l10n.backupCountDuplicates,
                '${result.duplicates.length}',
              ),
            ],
            if (asPatient) ..._doubts(preview),
            if (result.deletedVideos > 0)
              _CountRow(l10n.videoCountDeleted, '${result.deletedVideos}'),
          ],
        ),
      ),
      for (final match in result.children)
        if (!match.recognized && _candidates(preview, match).isNotEmpty)
          _childQuestion(preview, match),
      for (final child in result.erasedHere) _erasedHereCard(child),
      for (final child in result.erasedThere) _erasedThereCard(child),
      for (final conflict in result.conflicts)
        _conflictCard(text, conflict, author),
      for (final pair in result.duplicates)
        _duplicateCard(preview, text, pair, author),
      if (result.updated.isNotEmpty)
        _ChangesCard(
          title: l10n.backupUpdatedTitle,
          lines: [
            for (final change in result.updated.take(_listed))
              (
                text.title(change.key.table, change.mine),
                switch (text.change(change)) {
                  '' => l10n.backupUpdatedInside,
                  final detail => detail,
                },
              ),
          ],
          hidden: result.updated.length - _listed,
        ),
      if (result.deleted.isNotEmpty)
        _ChangesCard(
          title: l10n.backupDeletedTitle,
          lines: [
            for (final change in result.deleted.take(_listed))
              (text.title(change.key.table, change.mine), ''),
          ],
          hidden: result.deleted.length - _listed,
        ),
      if (!asPatient) _settingsCard(preview),
      if (result.future > 0) NoticeBox(title: l10n.backupFuture(result.future)),
      if (result.sharedDays > 0) ...[
        Hint(l10n.backupSharedDays(result.sharedDays)),
        const SizedBox(height: 12),
      ],
      if (unanswered)
        Hint(l10n.backupAnswerFirst)
      else if (undecided)
        Hint(l10n.backupDuplicateFirst)
      else if (result.isEmpty && _answers.deletedChildren.isEmpty)
        AppCard(child: Text(l10n.backupNothingNew)),
      const SizedBox(height: 8),
      if (_exchange.pickedVideos != null)
        ArchiveVideosChoice(
          videos: preview.file.videos?.files ?? const [],
          value: _withVideos,
          importing: true,
          onChanged: _working
              ? null
              : (value) => setState(() => _withVideos = value),
        ),
      if (asPatient)
        ConsentCard(
          value: _consentedAt != null,
          missing: _consentMissing,
          onChanged: (value) => setState(
            () => _consentedAt = value ? ref.read(clockProvider)() : null,
          ),
        ),
      if (canImport)
        PrimaryButton(
          label: asPatient
              ? l10n.doctorImportButton
              : result.isEmpty && !unanswered && !_withVideos
              ? (deletes ? l10n.commonDone : l10n.commonSave)
              : result.isEmpty && !unanswered
              ? l10n.videoFromArchive
              : l10n.backupImportRecords(total),
          onPressed: _working || unanswered || undecided
              ? null
              : () => _apply(total),
        ),
      SecondaryButton(
        label: result.isEmpty && !unanswered && !canImport
            ? l10n.commonDone
            : l10n.commonCancel,
        onPressed: _working ? null : _restart,
      ),
      Hint(asPatient ? l10n.doctorImportUndoable : l10n.backupImportUndoable),
    ];
  }

  static const _listed = 30;

  List<Widget> _doneCards(int count) {
    final l10n = context.l10n;
    final asPatient = _asPatient;
    return [
      for (final trouble in _trouble)
        NoticeBox(
          title: switch (trouble) {
            ImportTrouble.undo => l10n.backupTroubleUndo,
            ImportTrouble.settings => l10n.backupTroubleSettings,
            ImportTrouble.videos => l10n.backupTroubleVideos,
            ImportTrouble.deletion => l10n.backupTroubleDeletion,
          },
        ),
      if (_failedVideos > 0)
        NoticeBox(title: l10n.videoFromArchiveFailed(_failedVideos)),
      EmptyState(
        icon: Icons.check,
        tone: BadgeTone.green,
        title: asPatient ? l10n.doctorImported : l10n.backupImported(count),
        body: asPatient
            ? l10n.doctorImportedBody
            : _final
            ? l10n.backupImportedFinal
            : _trouble.contains(ImportTrouble.undo)
            ? null
            : l10n.backupImportUndoable,
        actionLabel: l10n.commonDone,
        onAction: () =>
            asPatient ? _leaveDoctor() : context.go(TodayRoutes.today),
      ),
      if (ref.watch(importUndoProvider).value case final undo?)
        SecondaryButton(
          label: l10n.backupUndo,
          onPressed: _working ? null : () => _undo(undo),
        ),
    ];
  }

  // ------------------------------------------------------------ въпроси

  Widget _childQuestion(ImportPreview preview, ChildMatch match) {
    final l10n = context.l10n;
    final id = match.theirs.id;
    final answered = _answers.children.containsKey(id);
    final name = '${match.theirs['name']}';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(l10n.backupChildQuestion(name)),
          Text(l10n.backupChildQuestionBody),
          const SizedBox(height: 12),
          for (final mine in _candidates(preview, match))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ChoiceTile(
                label: l10n.backupChildSame('${mine['name']}'),
                hint: '${mine['birth_date']}',
                icon: Icons.person_outline,
                tone: BadgeTone.blue,
                exclusive: true,
                selected: answered && _answers.children[id] == mine.id,
                onTap: () => _asPatient
                    ? _joinPatient(id, name, mine)
                    : _answerChild(id, mine.id),
              ),
            ),
          ChoiceTile(
            label: l10n.backupChildOther,
            hint: '$name, ${match.theirs['birth_date']}',
            icon: Icons.person_add_alt,
            tone: BadgeTone.green,
            exclusive: true,
            // При лекаря без избор е друго дете: грешното събиране смесва
            // записите на двама пациенти.
            selected: (answered || _asPatient) && _answers.children[id] == null,
            onTap: () => _answerChild(id, null),
          ),
          if (_answers.children[id] != null) ...[
            const SizedBox(height: 12),
            Hint(l10n.backupChildPlanTwice),
          ],
        ],
      ),
    );
  }

  /// Само за четене: лекарят не решава вместо родителите.
  List<Widget> _doubts(ImportPreview preview) {
    final l10n = context.l10n;
    final doubts = doubtsIn({
      for (final MapEntry(key: table, value: rows) in preview.mine.entries)
        table: {
          for (final row in {...rows, ...preview.result.writes[table]!}.values)
            if (preview.result.children.any(
              (match) => (match.mine?.id ?? match.theirs.id) == row.childId,
            ))
              row.id: row,
        },
    }, preview.file.exportedAt);
    return [
      _CountRow(l10n.backupCountDuplicates, '${doubts.episodes}'),
      _CountRow(l10n.doctorCountDiffers, '${doubts.answers}'),
    ];
  }

  /// Кое тукашно дете може да е това от файла. При лекаря само със същата
  /// рождена дата.
  List<rows.Row> _candidates(ImportPreview preview, ChildMatch match) {
    final taken = {
      for (final other in preview.result.children)
        if (other.theirs.id != match.theirs.id) other.mine?.id,
    };
    return [
      for (final mine in preview.mine[childrenTable]!.values)
        if (!mine.isDeleted &&
            !taken.contains(mine.id) &&
            (!_asPatient || mine['birth_date'] == match.theirs['birth_date']))
          mine,
    ];
  }

  Future<void> _joinPatient(String theirs, String name, rows.Row mine) async {
    final l10n = context.l10n;
    final agreed = await confirm(
      context,
      title: l10n.doctorJoinTitle,
      body: l10n.doctorJoinBody(name, '${mine['name']}'),
      confirmLabel: l10n.doctorJoin,
    );
    if (agreed && mounted) _answerChild(theirs, mine.id);
  }

  /// Детето е изтрито тук завинаги: връща се само по изричен избор.
  Widget _erasedHereCard(rows.Row child) {
    final l10n = context.l10n;
    return _YesNoCard(
      title: '${child['name']}',
      body: l10n.backupErasedHere,
      yes: l10n.backupErasedReturn,
      no: l10n.backupErasedKeep,
      value: _answers.returnedChildren.contains(child.id),
      onChanged: (yes) => _answer(
        _answers.copyWith(
          returnedChildren: yes
              ? {..._answers.returnedChildren, child.id}
              : _answers.returnedChildren.difference({child.id}),
        ),
      ),
    );
  }

  /// Детето е изтрито на другия телефон, а тук го има.
  Widget _erasedThereCard(rows.Row child) {
    final l10n = context.l10n;
    return _YesNoCard(
      title: '${child['name']}',
      body: l10n.backupErasedThere,
      yes: l10n.backupErasedDelete,
      no: l10n.backupErasedStay,
      value: _answers.deletedChildren.contains(child.id),
      onChanged: (yes) => _answer(
        _answers.copyWith(
          deletedChildren: yes
              ? {..._answers.deletedChildren, child.id}
              : _answers.deletedChildren.difference({child.id}),
        ),
      ),
    );
  }

  /// Двата отговора за всяко различно поле. С [suggest] е отбелязано
  /// предложеното; иначе нищо не е избрано, докато родителят не отговори.
  List<Widget> _fieldChoices(
    RecordText text,
    MergeConflict conflict,
    String author, {
    bool suggest = true,
  }) {
    final l10n = context.l10n;
    MergeSide? answered(FieldClash clash) =>
        suggest ? clash.chosen : _answers.fields[clash.key];
    return [
      for (final clash in conflict.fields)
        if (text.fieldChoice(conflict, clash) case final sides) ...[
          const SizedBox(height: 16),
          for (final (side, label, hint, icon) in [
            (
              MergeSide.mine,
              l10n.backupSideMine,
              sides.mine,
              Icons.phone_android,
            ),
            (MergeSide.theirs, author, sides.theirs, Icons.download_outlined),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ChoiceTile(
                label: label,
                hint: hint,
                icon: icon,
                tone: BadgeTone.blue,
                exclusive: true,
                selected: answered(clash) == side,
                onTap: () => _answer(
                  _answers.copyWith(
                    fields: {..._answers.fields, clash.key: side},
                  ),
                ),
              ),
            ),
        ],
    ];
  }

  /// Спорните полета едно по едно; останалото вече е събрано.
  Widget _fieldsCard(RecordText text, MergeConflict conflict, String author) {
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(text.title(conflict.key.table, conflict.mine)),
          Text(l10n.backupConflictFields),
          ..._fieldChoices(text, conflict, author),
        ],
      ),
    );
  }

  /// Настройките от файла: на нов телефон се предлагат, заварените остават,
  /// докато родителят не избере друго.
  Widget _settingsCard(ImportPreview preview) {
    final l10n = context.l10n;
    final file = preview.file;
    final store = ref.read(settingsStoreProvider);
    final number = file.settings['emergency.number'];
    final reminder = {
      for (final MapEntry(:key, :value) in file.settings.entries)
        if (key.startsWith('reminders.')) key: value,
    };
    bool differs(Map<String, Object?> values) =>
        values.entries.any((e) => store.get<Object>(e.key) != e.value);
    final offers = [
      if (number is String && differs({'emergency.number': number}))
        (
          'emergency.number',
          {'emergency.number': number} as Map<String, Object?>,
          l10n.backupSettingNumber(number),
          l10n.backupSettingHere(ref.read(emergencyNumberProvider)),
        ),
      if (differs(reminder))
        (
          'reminders',
          reminder,
          _reminderText(
            reminder[ReminderSettings.dailyKey] as bool? ?? true,
            reminder[ReminderSettings.dailyTimeKey] as String? ??
                '${const ReminderSettings().dailyTime}',
          ),
          l10n.backupSettingHere(
            _reminderText(
              ref.read(reminderSettingsProvider).daily,
              '${ref.read(reminderSettingsProvider).dailyTime}',
            ),
          ),
        ),
    ];
    if (offers.isEmpty) return const SizedBox.shrink();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(l10n.backupSettingsTitle),
          Text(l10n.backupSettingsBody),
          for (final (id, values, title, here) in offers)
            Material(
              type: MaterialType.transparency,
              child: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(title),
                subtitle: Text(here),
                value: _settings[id] ?? _suggestsSetting(preview, values),
                onChanged: _working
                    ? null
                    : (value) => setState(() => _settings[id] = value ?? false),
              ),
            ),
        ],
      ),
    );
  }

  String _reminderText(bool on, String time) => on
      ? context.l10n.backupSettingReminder(time)
      : context.l10n.backupSettingReminderOff;

  /// Предварително отбелязано е само на нов телефон, без деца. 112 на
  /// заварен телефон може да е изборът на родителя.
  bool _suggestsSetting(ImportPreview preview, Map<String, Object?> values) =>
      preview.mine[childrenTable]!.isEmpty &&
      values.keys.every(
        (key) => ref.read(settingsStoreProvider).get<Object>(key) == null,
      );

  /// Избраните настройки: ключ и стойност от файла.
  Map<String, Object?> _chosenSettings(ImportPreview preview) {
    if (_asPatient) return const {};
    final file = preview.file;
    final store = ref.read(settingsStoreProvider);
    final result = <String, Object?>{};
    for (final id in const ['emergency.number', 'reminders']) {
      final values = {
        for (final MapEntry(:key, :value) in file.settings.entries)
          if (key == id || key.startsWith('$id.')) key: value,
      };
      if (_settings[id] ?? _suggestsSetting(preview, values)) {
        result.addAll(values);
      }
    }
    return result..removeWhere((key, value) => store.get<Object>(key) == value);
  }

  Widget _conflictCard(RecordText text, MergeConflict conflict, String author) {
    if (conflict.fields.isNotEmpty) return _fieldsCard(text, conflict, author);
    final l10n = context.l10n;
    final sides = text.difference(conflict);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(text.title(conflict.key.table, conflict.mine)),
          Text(switch (conflict.kind) {
            ConflictKind.deleted when conflict.key.table == 'attachments' =>
              conflict.mine['kind'] == AttachmentKind.photo.name
                  ? l10n.backupPhotoConflict
                  : l10n.videoConflictBody,
            ConflictKind.edited => l10n.backupConflictBody,
            ConflictKind.deleted when conflict.key.table == childrenTable =>
              l10n.backupConflictChild,
            ConflictKind.deleted => l10n.backupConflictDeleted,
            ConflictKind.sameSlot => l10n.backupConflictSameDay,
          }),
          const SizedBox(height: 12),
          for (final (side, label, hint, icon) in [
            (
              MergeSide.mine,
              l10n.backupSideMine,
              sides.mine,
              Icons.phone_android,
            ),
            (MergeSide.theirs, author, sides.theirs, Icons.download_outlined),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ChoiceTile(
                label: label,
                hint: hint,
                icon: icon,
                tone: BadgeTone.blue,
                exclusive: true,
                selected: conflict.chosen == side,
                onTap: () => _answer(
                  _answers.copyWith(
                    conflicts: {..._answers.conflicts, conflict.key: side},
                  ),
                ),
              ),
            ),
          if (conflict.kind == ConflictKind.deleted && _hasVideos(conflict.key))
            Hint(l10n.videoConflictEpisode),
        ],
      ),
    );
  }

  /// Към пристъпа има видео, чийто файл е на този телефон. При изгубена база
  /// видеото се знае само от архива, а там може да е изтрито с пристъпа.
  bool _hasVideos(RecordKey key) =>
      key.table == episodesTable &&
      [
        for (final row in _preview!.mine['attachments']!.values)
          if (!row.isDeleted) row,
        ..._preview!.file.rows['attachments']!.values,
      ].any(
        (row) =>
            row['episode_id'] == key.id &&
            ref.read(videoStoreProvider).has(row['file_name']! as String),
      );

  Widget _duplicateCard(
    ImportPreview preview,
    RecordText text,
    PossibleDuplicate pair,
    String author,
  ) {
    final l10n = context.l10n;
    final mine = preview.mine[episodesTable]![pair.mineId]!;
    final theirs = preview.file.rows[episodesTable]![pair.theirsId]!;
    final answer = _answers.sameEpisode[pair];
    void choose(bool same) => _answer(
      _answers.copyWith(sameEpisode: {..._answers.sameEpisode, pair: same}),
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(l10n.backupDuplicateTitle),
          Text('${l10n.backupSideMine}: ${text.episodeLine(mine)}'),
          Text('$author: ${text.episodeLine(theirs)}'),
          const SizedBox(height: 12),
          AdaptiveGrid(
            children: [
              ChoiceTile(
                label: l10n.backupDuplicateYes,
                icon: Icons.looks_one_outlined,
                tone: BadgeTone.blue,
                exclusive: true,
                selected: answer == true,
                onTap: () => choose(true),
              ),
              ChoiceTile(
                label: l10n.backupDuplicateNo,
                icon: Icons.looks_two_outlined,
                tone: BadgeTone.blue,
                exclusive: true,
                selected: answer == false,
                onTap: () => choose(false),
              ),
            ],
          ),
          if (answer == true) ...[
            const SizedBox(height: 8),
            if (preview.result.joins[pair] case final join?
                when join.fields.isNotEmpty) ...[
              Text(l10n.backupDuplicateFields),
              ..._fieldChoices(text, join, author, suggest: false),
              Hint(l10n.backupDuplicateAid),
            ] else
              Hint(l10n.backupDuplicateKept),
          ],
        ],
      ),
    );
  }

  // ----------------------------------------------------------- действия

  bool _unanswered(ImportPreview preview) =>
      !_asPatient &&
      preview.mine[childrenTable]!.isNotEmpty &&
      preview.result.children.any(
        (match) =>
            !match.recognized &&
            !_answers.children.containsKey(match.theirs.id),
      );

  RecordText _recordText(ImportPreview preview) => RecordText(
    ref.read(databaseProvider),
    context.l10n,
    RuleContext(
      zone: ref.read(dayZoneProvider),
      now: ref.read(clockProvider)(),
    ),
    [preview.mine, preview.file.rows],
  );

  String _archiveTitle(String? author, DateTime at) {
    final day = ref.read(dayZoneProvider).dayOf(at);
    final date = context.formats.fullDate(day);
    return author == null
        ? context.l10n.backupFrom(date)
        : context.l10n.backupFromAuthor(author, date);
  }

  /// Показва напредъка и превръща всяка грешка в разбираем текст.
  Future<void> _work(Future<void> Function() action) async {
    final l10n = context.l10n;
    setState(() {
      _working = true;
      _error = null;
    });
    String? error;
    try {
      await action();
    } on BackupException catch (exception) {
      error = l10n.backupProblem(exception.problem);
    } on Object {
      error = l10n.backupErrorImport;
    }
    if (!mounted) return;
    setState(() {
      _working = false;
      _error = error;
    });
  }

  /// Който не идва от режима за лекар, отива при пациента там.
  void _leaveDoctor() => widget.asPatient && context.canPop()
      ? context.pop()
      : context.go(DoctorRoutes.patients);

  Future<ImportPreview> _look(ArchiveContent content, MergeAnswers answers) {
    final service = ref.read(backupServiceProvider);
    return _asPatient
        ? service.previewPatient(content, answers)
        : service.preview(content, answers);
  }

  Future<void> _pick() => _take(_exchange.pick);

  /// Един и същ път за избран и за отворен отвън файл.
  Future<void> _take(Future<IncomingFile?> Function() source) =>
      _work(() async {
        final file = await source();
        if (file == null) return;
        _file = file;
        // Съгласието е за точно този файл.
        _forgetConsent();
        _ofPatient = false;
      });

  void _forgetConsent() {
    _consentedAt = null;
    _consentMissing = false;
  }

  Future<void> _open() => _work(() async {
    final service = ref.read(backupServiceProvider);
    final content = await service.open(_file!.bytes, _password.text);
    final owner = widget.asPatient
        ? ArchiveOwner.patient
        : await archiveOwner(
            ref.read(databaseProvider),
            SyncState.read(ref.read(settingsStoreProvider)),
            content,
          );
    if (owner != ArchiveOwner.unknown) {
      _ofPatient = owner == ArchiveOwner.patient;
      _preview = await _look(content, _answers);
    }
    _content = content;
    _password.clear();
  });

  Future<void> _answerOwner(bool ofPatient) => _work(() async {
    _ofPatient = ofPatient;
    _preview = await _look(_content!, _answers);
  });

  void _answerChild(String theirs, String? mine) => _answer(
    // Другите отговори са за предишното съпоставяне.
    MergeAnswers(
      children: {..._answers.children, theirs: mine},
      returnedChildren: _answers.returnedChildren,
      deletedChildren: _answers.deletedChildren,
    ),
  );

  Future<void> _answer(MergeAnswers answers) => _work(() async {
    final preview = await _look(_content!, answers);
    _answers = answers;
    _preview = preview;
  });

  Future<void> _apply(int count) async {
    if (_asPatient && _consentedAt == null) {
      return setState(() => _consentMissing = true);
    }
    final videos = _preview!.file.videos;
    if (_withVideos && !hasSpaceForVideos(ref, videos?.files ?? const [])) {
      return setState(() => _error = context.l10n.videoFromArchiveSpace);
    }
    if (_answers.deletedChildren.isNotEmpty) {
      final l10n = context.l10n;
      final agreed = await confirm(
        context,
        title: l10n.backupErasedQuestion,
        body: l10n.backupErasedBody,
        confirmLabel: l10n.backupErasedDelete,
      );
      if (!agreed || !mounted) return;
    }
    await _import(count);
  }

  /// Видеата са след записите: повредено видео не бива да спре дневника.
  Future<int> _receiveVideos(ArchiveContent content) async {
    final source = _exchange.pickedVideos;
    final videos = content.videos;
    if (!_withVideos || source == null || videos == null) return 0;
    final names = await missingVideos(ref, content, asPatient: _asPatient);
    try {
      return await importVideos(
        ref,
        source: source,
        videos: videos,
        names: names,
      );
    } on Object {
      return names.length;
    }
  }

  Future<void> _import(int count) => _work(() async {
    final service = ref.read(backupServiceProvider);
    final Set<ImportTrouble> trouble;
    try {
      trouble = _asPatient
          ? await service.applyPatient(_preview!, consentAt: _consentedAt!)
          : await service.apply(
              _preview!,
              settings: _chosenSettings(_preview!),
            );
    } on BackupException catch (error) {
      if (error.problem == BackupProblem.changedMeanwhile) {
        // Новият преглед се показва заедно със съобщението.
        _preview = await _look(_content!, _answers);
      }
      rethrow;
    }
    // Оттук нататък записите са внесени: грешка не значи неуспех, а се
    // казва какво точно не е станало.
    ref
      ..invalidate(importUndoProvider)
      ..invalidate(emergencyNumberProvider)
      ..invalidate(reminderSettingsProvider)
      // Часът на архива е в настройките, а не в базата.
      ..invalidate(patientContextProvider);
    try {
      _failedVideos = await _receiveVideos(_content!);
      await _exchange.clearPicked();
    } on Object {
      trouble.add(ImportTrouble.videos);
    }
    // Изтриването чисти и копието за отмяна: то е завинаги.
    _final = false;
    for (final id in _answers.deletedChildren) {
      try {
        await ref.read(childDeletionProvider).delete(id);
        _final = true;
      } on Object {
        trouble.add(ImportTrouble.deletion);
      }
    }
    _trouble = trouble;
    _settings.clear();
    ref.invalidate(importUndoProvider);
    _withVideos = false;
    _forgetConsent();
    _imported = count;
    _file = null;
    _content = null;
    _preview = null;
    _answers = const MergeAnswers();
  });

  Future<void> _undo(ImportUndo undo) async {
    final l10n = context.l10n;
    final agreed = await confirm(
      context,
      title: l10n.backupUndoQuestion,
      body: l10n.backupUndoBody,
      confirmLabel: l10n.backupUndo,
    );
    if (!agreed || !mounted) return;
    await _work(() async {
      String message;
      try {
        final kept = await ref.read(backupServiceProvider).undoLast(undo);
        message = kept == 0 ? l10n.backupUndone : l10n.backupUndoneKept(kept);
      } on BackupException catch (error) {
        if (error.problem != BackupProblem.undoneInPart) rethrow;
        message = l10n.backupProblem(error.problem);
      }
      ref
        ..invalidate(importUndoProvider)
        ..invalidate(emergencyNumberProvider)
        ..invalidate(reminderSettingsProvider)
        ..invalidate(patientContextProvider);
      _forgetConsent();
      _ofPatient = false;
      _imported = null;
      if (mounted) {
        showMessage(context, message);
      }
    });
  }

  void _restart() => setState(() {
    unawaited(_exchange.clearPicked());
    _withVideos = false;
    _forgetConsent();
    _ofPatient = false;
    _file = null;
    _content = null;
    _preview = null;
    _answers = const MergeAnswers();
    _error = null;
    _settings.clear();
    _password.clear();
  });
}

/// Въпрос за дете с безопасен отговор по подразбиране: „не“.
class _YesNoCard extends StatelessWidget {
  const _YesNoCard({
    required this.title,
    required this.body,
    required this.yes,
    required this.no,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String body;
  final String yes;
  final String no;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CardTitle(title),
        Text(body),
        const SizedBox(height: 12),
        for (final (answer, label, icon) in [
          (false, no, Icons.close),
          (true, yes, Icons.check),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ChoiceTile(
              label: label,
              icon: icon,
              tone: BadgeTone.blue,
              exclusive: true,
              selected: value == answer,
              onTap: () => onChanged(answer),
            ),
          ),
      ],
    ),
  );
}

class _CountRow extends StatelessWidget {
  const _CountRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final large = isLargeText(context);
    final amount = Text(
      value,
      textAlign: large ? TextAlign.start : TextAlign.end,
      style: Theme.of(context).textTheme.titleSmall,
    );
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: large
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(label), amount],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: Text(label)),
                  const SizedBox(width: 12),
                  Expanded(flex: 2, child: amount),
                ],
              ),
      ),
    );
  }
}

/// Какво би се променило: заглавие на записа и „беше → става“.
class _ChangesCard extends StatelessWidget {
  const _ChangesCard({
    required this.title,
    required this.lines,
    required this.hidden,
  });

  final String title;
  final List<(String, String)> lines;
  final int hidden;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(title),
          for (final (index, (record, detail)) in lines.indexed)
            AppListRow(
              divider: index > 0,
              title: record,
              subtitle: detail.isEmpty ? null : detail,
            ),
          if (hidden > 0) Hint(l10n.backupMoreChanges(hidden)),
        ],
      ),
    );
  }
}
