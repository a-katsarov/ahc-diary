// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/device/crash_log.dart';
import '../../widgets/widgets.dart';
import 'feedback_letter.dart';
import 'feedback_providers.dart';

/// Грешка, идея или въпрос. Приложението само подготвя писмото; изпраща го
/// родителят от своята поща.
class FeedbackPage extends ConsumerStatefulWidget {
  const FeedbackPage({super.key});

  @override
  ConsumerState<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends ConsumerState<FeedbackPage> {
  late final _message = TextEditingController(
    text: ref.read(feedbackDraftProvider).message,
  );

  FeedbackDrafts get _drafts => ref.read(feedbackDraftProvider.notifier);

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  FeedbackLetter _letter(FeedbackDraft draft) => FeedbackLetter(
    context.l10n,
    draft: draft,
    facts: ref.read(crashLogProvider).facts,
    reports: ref.read(crashReportsProvider),
  );

  /// Писмото, ако има какво да се прати; иначе казва какво липсва.
  FeedbackLetter? _ready() {
    final letter = _letter(ref.read(feedbackDraftProvider));
    if (!letter.isEmpty) return letter;
    showMessage(context, context.l10n.feedbackWriteMessage);
    return null;
  }

  Future<void> _openMail() async {
    final letter = _ready();
    if (letter == null) return;
    final l10n = context.l10n;
    final address = ref.read(feedbackAddressProvider);
    var uri = letter.mailto(address);
    if ('$uri'.length > FeedbackLetter.maxUriLength) {
      // Пощата може да отреже дългия текст без предупреждение.
      final open = await confirm(
        context,
        title: l10n.feedbackLongTitle,
        body: l10n.feedbackLongBody,
        confirmLabel: l10n.feedbackLongConfirm,
      );
      if (!open) return;
      await Clipboard.setData(ClipboardData(text: letter.body));
      uri = letter.mailto(address, withBody: false);
    }
    final opened = await ref.read(mailOpenerProvider)(uri);
    if (opened || !mounted) return;
    final copy = await confirm(
      context,
      title: l10n.feedbackNoMailTitle,
      body: address.isEmpty
          ? l10n.feedbackNoMailBody
          : l10n.feedbackNoMailBodyAddress(address),
      confirmLabel: l10n.feedbackCopy,
      cancelLabel: l10n.commonClose,
    );
    if (copy) await _copy(letter.body, l10n.feedbackCopied);
  }

  Future<void> _copy(String text, String done) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) showMessage(context, done);
  }

  void _clearMessage() {
    final before = _message.text;
    // „Отмени“ стои и след затваряне на екрана.
    final drafts = _drafts;
    void set(String text) => drafts.change((d) => d.copyWith(message: text));
    void restore() {
      drafts.canRestore = false;
      set(before);
    }

    set('');
    showMessage(context, context.l10n.feedbackMessageCleared, onUndo: restore);
    drafts.canRestore = true;
  }

  void _typed(String text) {
    final drafts = _drafts;
    drafts.change((d) => d.copyWith(message: text));
    if (!drafts.canRestore) return;
    // Иначе „Отмени“ би заместило новия текст със стария.
    drafts.canRestore = false;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  void _delete() {
    ref.read(crashReportsProvider.notifier).clear();
    showMessage(context, context.l10n.feedbackDeleted);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(feedbackDraftProvider);
    // Изчистване и „Отмени“ сменят текста и отвън, дори при нов екран.
    ref.listen(feedbackDraftProvider, (_, next) {
      if (next.message != _message.text) _message.text = next.message;
    });
    final reports = ref.watch(crashReportsProvider);
    final address = ref.watch(feedbackAddressProvider);
    return AppPage(
      title: l10n.feedbackTitle,
      children: [
        if (reports.isNotEmpty)
          NoticeBox(
            title: whatHappened(l10n, reports),
            body: [
              if (ref.watch(recordsAreSafeProvider)) l10n.feedbackRecordsSafe,
              l10n.feedbackDetailsLocal,
            ].join(' '),
          ),
        SectionTitle(l10n.feedbackAbout, first: reports.isEmpty),
        SegmentedChoice(
          label: l10n.feedbackAbout,
          values: FeedbackKind.values,
          labelOf: (kind) => FeedbackLetter.kindLabel(l10n, kind),
          selected: draft.kind,
          onChanged: (kind) => _drafts.change((d) => d.copyWith(kind: kind)),
        ),
        const SizedBox(height: 22),
        TextField(
          controller: _message,
          minLines: 5,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          // Въпреки молбата тук може да се напише нещо за детето.
          enableIMEPersonalizedLearning: false,
          decoration: InputDecoration(
            labelText: l10n.feedbackMessage,
            // Въпросът в полето се вижда и преди докосване.
            floatingLabelBehavior: FloatingLabelBehavior.always,
            hintText: switch (draft.kind) {
              FeedbackKind.bug => l10n.feedbackHintBug,
              FeedbackKind.idea => l10n.feedbackHintIdea,
              FeedbackKind.question => l10n.feedbackHintQuestion,
            },
            hintMaxLines: 5,
          ),
          onChanged: _typed,
        ),
        if (draft.message.isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: _clearMessage,
              icon: const Icon(Icons.backspace_outlined),
              label: Text(l10n.feedbackClearMessage),
            ),
          ),
        const SizedBox(height: 14),
        NoticeBox(
          title: l10n.feedbackNoHealthData,
          body: l10n.feedbackNoHealthDataWhy,
        ),
        _TechnicalCard(draft: draft, letter: _letter(draft)),
        PrimaryButton(
          label: l10n.feedbackOpenMail,
          icon: Icons.edit_note,
          onPressed: _openMail,
        ),
        SecondaryButton(
          label: l10n.feedbackCopy,
          onPressed: () {
            final letter = _ready();
            if (letter != null) _copy(letter.body, l10n.feedbackCopied);
          },
        ),
        Hint(l10n.feedbackNothingSent),
        const SizedBox(height: 12),
        if (address.isEmpty)
          Hint(l10n.feedbackNoAddress)
        else
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: AppListRow(
              divider: false,
              title: address,
              subtitle: l10n.feedbackAddressHint,
              // При едър текст адресът заема целия ред, за да не се пречупи.
              trailing: isLargeText(context) ? null : const Icon(Icons.copy),
              onTap: () => _copy(address, l10n.feedbackAddressCopied),
            ),
          ),
        if (reports.isNotEmpty)
          SecondaryButton(label: l10n.feedbackDelete, onPressed: _delete),
      ],
    );
  }
}

class _TechnicalCard extends ConsumerWidget {
  const _TechnicalCard({required this.draft, required this.letter});

  final FeedbackDraft draft;
  final FeedbackLetter letter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final drafts = ref.read(feedbackDraftProvider.notifier);
    final small = Theme.of(context).textTheme.bodySmall;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(l10n.feedbackTechnical),
          Hint(l10n.feedbackTechnicalHint),
          const SizedBox(height: 12),
          SegmentedChoice(
            label: l10n.feedbackTechnical,
            values: const [true, false],
            labelOf: (add) =>
                add ? l10n.feedbackTechnicalAdd : l10n.feedbackTechnicalSkip,
            selected: draft.technical,
            onChanged: (add) =>
                drafts.change((d) => d.copyWith(technical: add)),
          ),
          if (draft.technical) ...[
            const SizedBox(height: 12),
            SecondaryButton(
              label: draft.preview ? l10n.feedbackHide : l10n.feedbackPreview,
              onPressed: () =>
                  drafts.change((d) => d.copyWith(preview: !d.preview)),
            ),
            if (draft.preview) ...[
              Text(
                letter.subject,
                style: small?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                letter.body,
                key: const ValueKey('feedback-preview'),
                style: small?.copyWith(color: AppColors.of(context).ink),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
