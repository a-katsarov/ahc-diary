// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../children/children_routes.dart';
import 'quick_record_controller.dart';
import 'quick_record_pending.dart';
import 'quick_record_transfer.dart';

/// Въпрос за едно докосване. Нищо не се решава и не се трие без отговор.
class QuickQuestionCard extends ConsumerWidget {
  const QuickQuestionCard(this.question, {super.key, required this.children});

  final QuickQuestion question;
  final List<Child> children;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(quickRecordProvider.notifier);
    final at = question.action.at;
    final when = at == null ? '' : quickWhen(context, ref, at);
    final episode = question.episode;
    final since = episode == null ? '' : quickWhen(context, ref, episode.start);
    final child = children.length > 1
        ? children.where((c) => c.id == question.childId).firstOrNull
        : null;

    Widget button(String label, Future<void> Function() onPressed) =>
        SecondaryButton(label: label, onPressed: () => unawaited(onPressed()));
    Widget delete([String? label]) => SecondaryButton(
      label: label ?? l10n.commonDelete,
      danger: true,
      onPressed: () async {
        final sure = await confirm(
          context,
          title: l10n.quickRecordDeleteTitle,
          body: l10n.quickRecordDeleteBody,
          confirmLabel: l10n.commonDelete,
        );
        if (sure) await controller.discard(question);
      },
    );
    final choose = [
      for (final child in children)
        button(
          l10n.quickRecordWaitingAssign(child.name),
          () => controller.assign(question, child.id),
        ),
      if (children.isEmpty)
        SecondaryButton(
          label: l10n.childAdd,
          onPressed: () => context.push(ChildrenRoutes.add),
        ),
      delete(),
    ];
    final (title, body, buttons, hint) = switch (question.kind) {
      QuickQuestionKind.unknownChild => (
        l10n.quickRecordWaitingTitle,
        l10n.quickRecordWaitingBody(when),
        choose,
        null,
      ),
      QuickQuestionKind.unassigned => (
        l10n.quickRecordWaitingTitle,
        l10n.quickRecordUnassignedBody(when),
        choose,
        null,
      ),
      QuickQuestionKind.damaged => (
        l10n.quickRecordDamagedTitle,
        l10n.quickRecordDamagedBody(when),
        choose,
        null,
      ),
      QuickQuestionKind.unreadable => (
        l10n.quickRecordDamagedTitle,
        l10n.quickRecordWaitingUnreadable,
        [delete()],
        null,
      ),
      QuickQuestionKind.wrongTime => (
        l10n.quickRecordFutureTitle,
        l10n.quickRecordFutureBody(when),
        [
          if (question.corrected case final corrected?)
            button(
              l10n.quickRecordFutureCorrected(
                quickWhen(context, ref, corrected),
              ),
              () => controller.setTime(question, corrected),
            ),
          button(l10n.quickRecordFutureChoose, () async {
            final chosen = await showDialog<Moment>(
              context: context,
              builder: (context) => const _ChooseTime(),
            );
            if (chosen != null) await controller.setTime(question, chosen);
          }),
          button(
            l10n.quickRecordFutureKeep,
            () => controller.acceptTime(question),
          ),
          delete(),
        ],
        null,
      ),
      QuickQuestionKind.cancelled => (
        l10n.quickRecordCancelledTitle(when),
        null,
        [
          button(
            l10n.quickRecordCancelledRestore,
            () => controller.restore(question),
          ),
          delete(l10n.quickRecordCancelledDelete),
        ],
        null,
      ),
      QuickQuestionKind.stillRunning => (
        l10n.quickRecordRunningTitle,
        l10n.quickRecordRunningBody(since, when),
        [
          button(
            l10n.quickRecordRunningNew,
            () => controller.separate(question),
          ),
          button(l10n.quickRecordRunningSame, () => controller.same(question)),
        ],
        l10n.quickRecordRunningHint,
      ),
      QuickQuestionKind.sameEpisode => (
        l10n.quickRecordSameTitle,
        l10n.quickRecordSameBody(since, when),
        [
          button(l10n.quickRecordSameYes, () => controller.same(question)),
          button(l10n.quickRecordSameNo, () => controller.separate(question)),
        ],
        at!.utc.isBefore(episode!.startedAt)
            ? l10n.quickRecordSameHint(when)
            : null,
      ),
    };
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(
            title, // До иконата дългите думи не се събират при едър текст.
            icon: isLargeText(context) ? null : Icons.help_outline,
            tone: BadgeTone.crimson,
          ),
          if (child != null) ...[
            Text(child.name, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
          ],
          if (body != null) Text(body),
          const SizedBox(height: 12),
          ...buttons,
          if (hint != null) Hint(hint),
        ],
      ),
    );
  }
}

/// Кога е започнал, когато часовникът е бил сгрешен. Бъдещ час не се приема.
class _ChooseTime extends ConsumerStatefulWidget {
  const _ChooseTime();

  @override
  ConsumerState<_ChooseTime> createState() => _ChooseTimeState();
}

class _ChooseTimeState extends ConsumerState<_ChooseTime> {
  late final Moment _now = ref
      .read(dayZoneProvider)
      .momentAt(ref.read(clockProvider)());
  late Day _day = _now.day;
  late ClockTime _time = _now.time;
  bool _future = false;

  void _save() {
    final chosen = ref.read(dayZoneProvider).momentOf(_day, _time);
    if (chosen.utc.isAfter(ref.read(clockProvider)().toUtc())) {
      return setState(() => _future = true);
    }
    Navigator.pop(context, chosen);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(
        l10n.quickRecordFutureChooseTitle,
        style: Theme.of(context).textTheme.titleLarge,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DateField(
            label: l10n.quickRecordFutureDay,
            value: _day,
            first: _now.day.addDays(-30),
            last: _now.day,
            onChanged: (day) => setState(() {
              _day = day;
              _future = false;
            }),
          ),
          const SizedBox(height: 12),
          TimeField(
            label: l10n.quickRecordFutureHour,
            value: _time,
            errorText: _future ? l10n.episodeErrorStartFuture : null,
            onChanged: (time) => setState(() {
              _time = time;
              _future = false;
            }),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonCancel),
        ),
        TextButton(onPressed: _save, child: Text(l10n.commonSave)),
      ],
    );
  }
}
