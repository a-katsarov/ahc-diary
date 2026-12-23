// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/device/screen_guard.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../widgets/widgets.dart';
import '../details/detail.dart';
import '../details/details_routes.dart';
import 'lock_card.dart';
import 'reminder_cards.dart';
import 'settings_routes.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final screenshots = ref.watch(screenshotsProvider);
    final children = ref.watch(childrenProvider).value ?? const [];
    // Дългите думи не се събират до иконата при едър текст.
    final large = isLargeText(context);
    return AppPage(
      title: l10n.settingsTitle,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardTitle(l10n.settingsLanguage),
              SegmentedChoice<AppLanguage>(
                label: l10n.settingsLanguage,
                values: AppLanguage.values,
                labelOf: (language) => switch (language) {
                  AppLanguage.english => l10n.settingsLanguageEnglish,
                  AppLanguage.bulgarian => l10n.settingsLanguageBulgarian,
                },
                selected: settings.language,
                onChanged: notifier.setLanguage,
              ),
            ],
          ),
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardTitle(l10n.settingsTheme),
              SegmentedChoice<ThemeChoice>(
                label: l10n.settingsTheme,
                values: ThemeChoice.values,
                labelOf: (theme) => switch (theme) {
                  ThemeChoice.system => l10n.settingsThemeSystem,
                  ThemeChoice.light => l10n.settingsThemeLight,
                  ThemeChoice.dark => l10n.settingsThemeDark,
                },
                selected: settings.theme,
                onChanged: notifier.setTheme,
              ),
            ],
          ),
        ),
        const ReminderProblems(),
        const DailyReminderCard(),
        const DoseReminderCard(),
        const BackupReminderCard(),
        const LockCard(),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardTitle(l10n.settingsScreenshots),
              OnOffChoice(
                label: l10n.settingsScreenshots,
                value: screenshots.allowed,
                onChanged: ref.read(screenshotsProvider.notifier).set,
              ),
              const SizedBox(height: 10),
              Hint(l10n.settingsScreenshotsHint),
              if (screenshots.refused) ...[
                const SizedBox(height: 12),
                NoticeBox(title: l10n.settingsScreenshotsRefused),
              ],
            ],
          ),
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardTitle(l10n.settingsFactors),
              Hint(l10n.settingsFactorsHint),
              const SizedBox(height: 6),
              for (final (index, child) in children.indexed)
                AppListRow(
                  divider: index > 0,
                  title: child.name,
                  subtitle: l10n.settingsFactorsCount(
                    child.selectedFactors?.length ?? Factor.defaults.length,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(SettingsRoutes.factors(child.id)),
                ),
            ],
          ),
        ),
        if (children.isNotEmpty)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardTitle(l10n.detailsTitle),
                Hint(l10n.detailsSettingsHint),
                const SizedBox(height: 6),
                for (final (index, child) in children.indexed)
                  AppListRow(
                    divider: index > 0,
                    title: child.name,
                    subtitle: l10n.detailsSettingsCount(
                      Detail.values.where(child.shows).length,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(DetailsRoutes.settings(child.id)),
                  ),
              ],
            ),
          ),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              AppListRow(
                divider: false,
                leading: large
                    ? null
                    : const IconBadge(Icons.info_outline, BadgeTone.blue),
                title: l10n.settingsAbout,
                subtitle: l10n.settingsAboutHint,
                onTap: () => context.push(SettingsRoutes.about),
              ),
              AppListRow(
                leading: large
                    ? null
                    : const IconBadge(
                        Icons.privacy_tip_outlined,
                        BadgeTone.green,
                      ),
                title: l10n.settingsPrivacy,
                subtitle: l10n.settingsPrivacyHint,
                onTap: () => context.push(SettingsRoutes.privacy),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// „Включено“ и „Изключено“, както в мокъпа.
class OnOffChoice extends StatelessWidget {
  const OnOffChoice({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SegmentedChoice<bool>(
    label: label,
    values: const [true, false],
    labelOf: (on) => on ? context.l10n.commonOn : context.l10n.commonOff,
    selected: value,
    onChanged: onChanged,
  );
}
