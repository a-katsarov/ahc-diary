// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/backup/archive_content.dart';
import '../../data/backup/archive_format.dart';
import '../../data/backup/archive_videos.dart';
import '../../data/backup/backup_failure.dart';
import '../../data/backup/csv_writer.dart';
import '../../data/backup/diary_rows.dart' show childrenTable;
import '../../data/backup/export_table.dart';
import '../../data/backup/file_exchange.dart';
import '../../data/backup/xlsx_writer.dart';
import '../../data/providers.dart';
import '../../data/video/video_failure.dart';
import '../../data/video/video_store.dart';
import '../../domain/models.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../video/archive_choice.dart';
import '../video/unlinked_card.dart';
import '../video/video_providers.dart';
import '../video/video_text.dart';
import 'backup_labels.dart';
import 'backup_providers.dart';
import 'export_sheets.dart';
import 'last_backup.dart';
import 'record_text.dart';

enum _Format { archive, xlsx, csv }

/// Изборът към началото на създаването: докато се прави файлът, екранът не
/// може да го смени.
typedef _Job = ({
  _Format format,
  String password,
  String? author,
  bool withVideos,
  bool withoutInvalid,
  Set<ExportSheet> sheets,
  CsvStyle style,
  SheetBuilder builder,
});

enum _Period { all, threeMonths, lastVisit }

/// Архив с парола, Excel и CSV.
class BackupPage extends StatelessWidget {
  const BackupPage({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
    title: context.l10n.backupTitle,
    children: [
      // Вижда се и без собствен профил.
      const UnlinkedVideosCard(always: true),
      ActiveChildContent(
        builder: (context, child) => _BackupForm(activeChild: child),
      ),
    ],
  );
}

class _BackupForm extends ConsumerStatefulWidget {
  const _BackupForm({required this.activeChild});

  final Child activeChild;

  @override
  ConsumerState<_BackupForm> createState() => _BackupFormState();
}

class _BackupFormState extends ConsumerState<_BackupForm> {
  final _password = TextEditingController();
  late final _author = TextEditingController(
    text: ref.read(settingsProvider).author,
  );
  var _format = _Format.archive;
  var _ownPassword = false;

  /// Предложената парола. Сменя се само с бутона, не и при друг формат.
  String? _suggested;

  /// Точно паролата, за която родителят е отбелязал „Записах я“.
  String? _writtenFor;

  /// Записите, които не могат да влязат в архива; тогава се пита.
  InvalidRecordsException? _invalid;
  var _period = _Period.all;
  late var _style = ref.read(settingsProvider).language == AppLanguage.english
      ? CsvStyle.comma
      : CsvStyle.semicolon;
  final _csvSheets = {
    ExportSheet.episodes,
    ExportSheet.days,
    ExportSheet.plan,
    ExportSheet.fields,
  };

  /// `null`, докато не е избирано: архивът е за всички, таблицата за едно.
  Set<String>? _childIds;
  bool _checked = false;
  bool _working = false;

  /// За повторния опит без невалидните записи.
  bool _lastSave = false;

  /// Видеата влизат само по избор.
  bool _withVideos = false;

  @override
  void initState() {
    super.initState();
    unawaited(_suggest());
  }

  Future<void> _suggest() async {
    final password = await newPassphrase(ref);
    if (mounted) setState(() => _suggested = password);
  }

  String get _currentPassword =>
      _ownPassword ? _password.text : _suggested ?? '';

  bool get _written =>
      _writtenFor != null &&
      _writtenFor!.isNotEmpty &&
      _writtenFor == _currentPassword;

  @override
  void dispose() {
    _password.dispose();
    _author.dispose();
    super.dispose();
  }

  bool get _isArchive => _format == _Format.archive;

  List<Child> _chosen(List<Child> all) {
    final ids =
        _childIds ??
        (_isArchive ? {for (final c in all) c.id} : {widget.activeChild.id});
    return [
      for (final child in all)
        if (ids.contains(child.id)) child,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final children = ref.watch(childrenProvider).value ?? [widget.activeChild];
    final chosen = _chosen(children);
    return PopScope(
      // Докато се пише файлът, „Назад“ би го прекъснало по средата.
      canPop: !_working,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Докато се прави файлът, паролата, форматът и изборът са заключени.
          AbsorbPointer(
            absorbing: _working,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (format, icon, tone, label, hint) in [
                  (
                    _Format.archive,
                    Icons.lock_outline,
                    BadgeTone.green,
                    l10n.backupFormatArchive,
                    l10n.backupFormatArchiveHint,
                  ),
                  (
                    _Format.xlsx,
                    Icons.table_chart_outlined,
                    BadgeTone.leaf,
                    l10n.backupFormatXlsx,
                    l10n.backupFormatXlsxHint,
                  ),
                  (
                    _Format.csv,
                    Icons.description_outlined,
                    BadgeTone.slate,
                    l10n.backupFormatCsv,
                    l10n.backupFormatCsvHint,
                  ),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ChoiceTile(
                      label: label,
                      hint: hint,
                      icon: icon,
                      tone: tone,
                      exclusive: true,
                      selected: _format == format,
                      onTap: () => setState(() => _format = format),
                    ),
                  ),
                const SizedBox(height: 8),
                if (_isArchive)
                  ..._archiveCards(l10n)
                else
                  ..._tableCards(chosen),
                if (children.length > 1) ...[
                  SectionTitle(l10n.backupForWhom),
                  ChipWrap(
                    children: [
                      for (final child in children)
                        ChoicePill(
                          label: child.name,
                          selected:
                              chosen.length == 1 &&
                              chosen.single.id == child.id,
                          onTap: () => setState(() => _childIds = {child.id}),
                        ),
                      ChoicePill(
                        label: l10n.backupAllChildren,
                        selected: chosen.length == children.length,
                        onTap: () => setState(
                          () => _childIds = {
                            for (final child in children) child.id,
                          },
                        ),
                      ),
                    ],
                  ),
                ],
                if (_isArchive && chosen.length < children.length)
                  if (ref
                          .watch(
                            movedAwayProvider(
                              [for (final c in chosen) c.id].join(','),
                            ),
                          )
                          .value
                      case final moved? when moved > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: NoticeBox(title: l10n.backupMovedAway(moved)),
                    ),
                if (!_isArchive) ..._periodFields(l10n, chosen),
                if (_isArchive) ...[
                  const SizedBox(height: 12),
                  ArchiveVideosChoice(
                    videos: _videosOf(chosen),
                    value: _withVideos,
                    importing: false,
                    onChanged: _working
                        ? null
                        : (value) => setState(() => _withVideos = value),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (_invalid case final invalid?) _invalidCard(chosen, invalid),
          if (_working)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Semantics(
                liveRegion: true,
                child: Column(
                  children: [
                    const LinearProgressIndicator(),
                    const SizedBox(height: 8),
                    Hint(l10n.backupWorking),
                  ],
                ),
              ),
            ),
          Builder(
            builder: (context) => PrimaryButton(
              label: l10n.backupCreateShare,
              icon: Icons.share_outlined,
              onPressed: _working
                  ? null
                  : () => _run(chosen, save: false, button: context),
            ),
          ),
          SecondaryButton(
            label: l10n.backupCreateSave,
            icon: Icons.save_alt,
            onPressed: _working ? null : () => _run(chosen, save: true),
          ),
          const LastBackupHint(),
        ],
      ),
    );
  }

  /// Кои записи пречат и архив без тях, със съгласие.
  Widget _invalidCard(List<Child> chosen, InvalidRecordsException invalid) {
    final l10n = context.l10n;
    const listed = 10;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(l10n.backupInvalidTitle),
          Text(l10n.backupInvalidBody),
          const SizedBox(height: 8),
          for (final record in invalid.records.take(listed))
            Text('• ${invalidRecordName(ref, l10n, record)}'),
          if (invalid.records.length > listed)
            Hint(l10n.backupMoreChanges(invalid.records.length - listed)),
          const SizedBox(height: 12),
          SecondaryButton(
            label: l10n.backupInvalidSkip(invalid.total),
            onPressed: _working
                ? null
                : () => _run(chosen, save: _lastSave, withoutInvalid: true),
          ),
        ],
      ),
    );
  }

  List<Widget> _archiveCards(AppLocalizations l10n) {
    final text = Theme.of(context).textTheme;
    return [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CardTitle(l10n.backupPasswordTitle),
            if (_ownPassword) ...[
              TextField(
                controller: _password,
                autocorrect: false,
                enableSuggestions: false,
                enableIMEPersonalizedLearning: false,
                decoration: InputDecoration(
                  labelText: l10n.backupPasswordOwn,
                  helperText: l10n.backupPasswordLength(minPasswordLength),
                  helperMaxLines: 3,
                  errorMaxLines: 3,
                  errorText: _checked && !_isLongEnough
                      ? l10n.backupPasswordLength(minPasswordLength)
                      : null,
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              Hint(l10n.backupPasswordOwnHint),
            ] else ...[
              PassphraseText(_suggested ?? ''),
              const SizedBox(height: 8),
              Hint(l10n.backupPasswordHint),
            ],
            const SizedBox(height: 12),
            if (!_ownPassword)
              SecondaryButton(
                label: l10n.backupPasswordAnother,
                onPressed: _working ? null : () => unawaited(_suggest()),
              ),
            SecondaryButton(
              label: _ownPassword
                  ? l10n.backupPasswordSuggested
                  : l10n.backupPasswordMine,
              onPressed: _working
                  ? null
                  : () => setState(() {
                      _ownPassword = !_ownPassword;
                      _checked = false;
                    }),
            ),
            NoticeBox(
              title: l10n.backupForgottenTitle,
              body: l10n.backupForgottenBody,
            ),
            Material(
              type: MaterialType.transparency,
              child: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(l10n.backupPasswordWritten),
                isError: _checked && !_written,
                value: _written,
                onChanged: _currentPassword.isEmpty
                    ? null
                    : (value) => setState(
                        () => _writtenFor = value ?? false
                            ? _currentPassword
                            : null,
                      ),
              ),
            ),
            if (_checked && !_written)
              Text(
                l10n.backupPasswordWrittenMissing,
                style: text.bodySmall?.copyWith(
                  color: AppColors.of(context).danger,
                ),
              ),
          ],
        ),
      ),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CardTitle(l10n.backupAuthor),
            TextField(
              controller: _author,
              maxLength: ArchiveContent.maxAuthorLength,
              decoration: InputDecoration(
                labelText: l10n.childName,
                counterText: '',
              ),
            ),
            const SizedBox(height: 8),
            Hint(l10n.backupAuthorHint),
          ],
        ),
      ),
    ];
  }

  List<Widget> _tableCards(List<Child> chosen) {
    final l10n = context.l10n;
    final isCsv = _format == _Format.csv;
    return [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CardTitle(l10n.backupSheetPreview(l10n.backupSheetEpisodes)),
            _EpisodesPreview(
              children: chosen,
              builderOf: () => _builder(chosen),
            ),
            const SizedBox(height: 10),
            Hint(isCsv ? l10n.backupCsvFiles : l10n.backupXlsxSheets),
          ],
        ),
      ),
      NoticeBox(
        title: l10n.backupUnprotectedTitle,
        body: l10n.backupUnprotectedBody,
      ),
      if (isCsv) ...[
        SectionTitle(l10n.backupCsvWhich),
        ChipWrap(
          children: [
            for (final sheet in ExportSheet.values)
              ChoicePill(
                label: l10n.exportSheet(sheet),
                selected: _csvSheets.contains(sheet),
                onTap: () => setState(() {
                  if (!_csvSheets.remove(sheet)) _csvSheets.add(sheet);
                }),
              ),
          ],
        ),
        SectionTitle(l10n.backupDelimiter, hint: l10n.backupDelimiterHint),
        SegmentedChoice(
          label: l10n.backupDelimiter,
          values: CsvStyle.values,
          labelOf: (style) => switch (style) {
            CsvStyle.semicolon => l10n.backupDelimiterSemicolon,
            CsvStyle.comma => l10n.backupDelimiterComma,
          },
          selected: _style,
          onChanged: (style) => setState(() => _style = style),
        ),
      ],
    ];
  }

  List<Widget> _periodFields(AppLocalizations l10n, List<Child> chosen) {
    final visit = lastVisitDay(ref, chosen, watch: true);
    final today = ref.watch(todayProvider);
    return [
      SectionTitle(l10n.backupPeriod),
      ChipWrap(
        children: [
          for (final (period, label) in [
            (_Period.all, l10n.backupPeriodAll),
            (_Period.threeMonths, l10n.backupPeriodMonths(3)),
            (_Period.lastVisit, l10n.backupPeriodVisit),
          ])
            ChoicePill(
              label: label,
              selected: _period == period,
              onTap: () => setState(() => _period = period),
            ),
        ],
      ),
      if (_period == _Period.lastVisit) ...[
        const SizedBox(height: 16),
        Text(l10n.backupVisitDate),
        const SizedBox(height: 8),
        DateField(
          label: l10n.commonDate,
          value: visit,
          first: today.addDays(-366 * 60),
          last: today,
          errorText: _checked && visit == null ? l10n.backupDateMissing : null,
          onChanged: (day) async {
            await rememberVisit(ref, chosen, day);
            if (mounted) setState(() {});
          },
        ),
      ],
    ];
  }

  SheetBuilder _builder(List<Child> chosen) {
    final today = ref.read(todayProvider);
    return SheetBuilder(
      context.l10n,
      RuleContext(
        zone: ref.read(dayZoneProvider),
        now: ref.read(clockProvider)(),
      ),
      first: switch (_period) {
        _Period.all => null,
        _Period.threeMonths => Day(today.year, today.month - 3, today.day),
        _Period.lastVisit => lastVisitDay(ref, chosen),
      },
    );
  }

  bool get _isLongEnough =>
      normalizePassword(_password.text).runes.length >= minPasswordLength;

  Future<void> _run(
    List<Child> chosen, {
    required bool save,
    BuildContext? button,
    bool withoutInvalid = false,
  }) async {
    final l10n = context.l10n;
    _lastSave = save;
    setState(() => _checked = true);
    if (_isArchive && (!_written || (_ownPassword && !_isLongEnough))) return;
    if (!_isArchive &&
        _period == _Period.lastVisit &&
        lastVisitDay(ref, chosen) == null) {
      return;
    }
    if (_format == _Format.csv && _csvSheets.isEmpty) {
      showMessage(context, l10n.backupCsvNone);
      return;
    }
    final origin = switch (button?.findRenderObject()) {
      final RenderBox box => box.localToGlobal(Offset.zero) & box.size,
      _ => null,
    };
    final author = _author.text.trim();
    final job = (
      format: _format,
      password: _currentPassword,
      author: author.isEmpty ? null : author,
      withVideos: _isArchive && _withVideos,
      withoutInvalid: withoutInvalid,
      sheets: {..._csvSheets},
      style: _style,
      builder: _builder(chosen),
    );
    final isArchive = job.format == _Format.archive;
    // Дете, което само е невалидно, не влиза в архива без невалидните записи.
    final leftOut = {
      if (withoutInvalid)
        for (final record in _invalid?.records ?? const <InvalidRecord>[])
          if (record.table == childrenTable) record.id,
    };
    FocusScope.of(context).unfocus();
    setState(() {
      _working = true;
      _invalid = null;
    });
    var message = l10n.backupErrorCreate;
    var skippedVideos = 0;
    (int, int)? partly;
    try {
      final exchange = ref.read(fileExchangeProvider);
      final videos = [
        if (job.withVideos)
          for (final child in chosen)
            ...await ref.read(storedVideosProvider(child.id).future),
      ];
      final bool done;
      if (videos.isEmpty) {
        final files = await _create(chosen, job);
        final saved = save ? await exchange.save(files) : 0;
        done = save
            ? saved == files.length
            : await exchange.share(files, origin: origin);
        if (saved > 0 && !done) partly = (saved, files.length);
      } else if (!hasSpaceForVideos(ref, videos)) {
        throw const VideoException(VideoProblem.noSpace);
      } else {
        final (:file, :skipped) = await _createWithVideos(chosen, videos, job);
        skippedVideos = skipped;
        done = save
            ? await exchange.saveFile(file)
            : await exchange.shareFile(file, origin: origin);
      }
      if (done && isArchive) {
        await ref.read(lastBackupProvider.notifier).remember([
          for (final child in chosen)
            if (!leftOut.contains(child.id)) child.id,
        ]);
      }
      message = switch (partly) {
        (final saved, final all) => l10n.backupSavedPartly(saved, all),
        null => done ? l10n.backupDone : l10n.backupCancelled,
      };
      if (done && skippedVideos > 0) {
        message = '$message ${l10n.videoSkipped(skippedVideos)}';
      }
    } on InvalidRecordsException catch (error) {
      _invalid = error;
      message = l10n.backupInvalidTitle;
    } on BackupException catch (error) {
      message = l10n.backupProblem(error.problem);
    } on VideoException catch (error) {
      message = l10n.videoProblem(error.problem);
    } on Object {
      // Остава общото съобщение; подробностите може да съдържат лични данни.
    }
    if (!mounted) return;
    setState(() {
      _working = false;
      _checked = false;
    });
    showMessage(context, message);
  }

  List<StoredVideo> _videosOf(List<Child> chosen) => [
    for (final child in chosen)
      ...?ref.watch(storedVideosProvider(child.id)).value,
  ];

  /// Архивът и видеата в един файл, писан на парчета.
  /// Видео, което не се отваря, се пропуска и се брои.
  Future<({File file, int skipped})> _createWithVideos(
    List<Child> chosen,
    List<StoredVideo> all,
    _Job job,
  ) async {
    final (:files, :skipped) = await checkedVideos(
      names: [for (final video in all) video.fileName],
      store: ref.read(videoStoreProvider),
      run: ref.read(backgroundRunnerProvider),
    );
    if (!mounted) throw StateError('left');
    final videos = videosForArchive(files);
    final archive = (await _create(chosen, job, videos)).single;
    final target = await ref.read(fileExchangeProvider).newFile(archive.name);
    await writeArchiveWithVideos(
      target: target,
      main: archive.bytes,
      videos: videos,
      store: ref.read(videoStoreProvider),
      run: ref.read(backgroundRunnerProvider),
    );
    return (file: target, skipped: skipped);
  }

  Future<List<OutgoingFile>> _create(
    List<Child> chosen,
    _Job job, [
    ArchiveVideos? videos,
  ]) async {
    final today = ref.read(todayProvider);
    if (job.format == _Format.archive) {
      final name = job.author;
      final bytes = await ref
          .read(backupServiceProvider)
          .create(
            password: job.password,
            childIds: {for (final child in chosen) child.id},
            author: name,
            videos: videos,
            withoutInvalid: job.withoutInvalid,
          );
      if (name != ref.read(settingsProvider).author) {
        await ref.read(changeAuthorProvider)(name);
      }
      return [
        (
          name: backupFileName(today, 'diary'),
          mimeType: 'application/octet-stream',
          bytes: bytes,
        ),
      ];
    }
    final records = [for (final child in chosen) await loadRecords(ref, child)];
    final tables = job.builder.build(records);
    final run = ref.read(backgroundRunnerProvider);
    if (job.format == _Format.xlsx) {
      return [
        (
          name: backupFileName(today, 'xlsx'),
          mimeType:
              'application/vnd.openxmlformats-officedocument'
              '.spreadsheetml.sheet',
          bytes: await run(_xlsx(tables)),
        ),
      ];
    }
    final wanted = [
      for (final sheet in ExportSheet.values)
        if (job.sheets.contains(sheet)) tables[sheet.index],
    ];
    return [
      for (final (index, table) in wanted.indexed)
        (
          name: backupFileName(
            today,
            'csv',
            wanted.length == 1 ? null : index + 1,
          ),
          mimeType: 'text/csv',
          bytes: await run(_csv(table, job.style)),
        ),
    ];
  }
}

/// Предложената парола. Пренася се само след тире, никога по средата на дума.
class PassphraseText extends StatelessWidget {
  const PassphraseText(this.password, {super.key});

  final String password;

  @override
  Widget build(BuildContext context) {
    final words = password.split('-');
    return Semantics(
      label: words.join(', '),
      excludeSemantics: true,
      child: Wrap(
        children: [
          for (final (index, word) in words.indexed)
            // При много едър текст дългата дума се смалява, а не се реже.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                index < words.length - 1 ? '$word-' : word,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
        ],
      ),
    );
  }
}

// Отделни функции: иначе към другия isolate тръгва и целият екран.
Future<Uint8List> Function() _xlsx(List<ExportTable> tables) =>
    () async => writeXlsx(tables);

Future<Uint8List> Function() _csv(ExportTable table, CsvStyle style) =>
    () async => writeCsv(table, style);

/// Последните няколко реда от листа „Пристъпи“, както ще излязат.
class _EpisodesPreview extends ConsumerWidget {
  const _EpisodesPreview({required this.children, required this.builderOf});

  final List<Child> children;
  final SheetBuilder Function() builderOf;

  static const _rows = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final records = [
      for (final child in children)
        ChildRecords(
          child: child,
          episodes: ref.watch(episodesProvider(child.id)).value ?? const [],
          parts: ref.watch(_partsProvider(child.id)).value ?? const [],
          aid: ref.watch(aidGivenProvider(child.id)).value ?? const [],
          planItems: ref.watch(planItemsProvider(child.id)).value ?? const [],
        ),
    ];
    final table = builderOf().table(ExportSheet.episodes, records);
    final titles = [
      if (children.length > 1) l10n.backupColChild,
      l10n.commonDate,
      l10n.backupColStart,
      l10n.backupColMinutes,
      l10n.backupColType,
      l10n.backupColWhere,
      l10n.backupColSeverity,
      l10n.backupColAid,
    ];
    final shown = [
      for (final title in titles)
        table.columns.indexWhere((column) => column.title == title),
    ];
    if (table.rows.isEmpty) return Hint(l10n.backupNoEpisodes);
    final rows = table.rows.reversed.take(_rows);
    final style = Theme.of(context).textTheme.bodySmall;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        children: [
          TableRow(
            children: [
              for (final title in titles)
                _cell(title, style?.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
          for (final row in rows)
            TableRow(
              children: [
                for (final column in shown)
                  _cell('${row[column] ?? ''}', style),
              ],
            ),
        ],
      ),
    );
  }

  Widget _cell(String text, TextStyle? style) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 5, 16, 5),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 240),
      child: Text(text, style: style),
    ),
  );
}

final _partsProvider = StreamProvider.autoDispose
    .family<List<EpisodePart>, String>(
      (ref, childId) =>
          ref.watch(episodesRepositoryProvider).parts.watchForChild(childId),
    );
