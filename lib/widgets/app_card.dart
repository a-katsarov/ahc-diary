// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:material_ui/material_ui.dart';

import '../app/theme/app_colors.dart';
import 'icon_badge.dart';

/// Текст над 130 %: тесните редове се подреждат един под друг.
bool isLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(16) > 16 * 1.3;

/// Бяла карта със сянка. С [onTap] цялата е бутон.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  static const _radius = BorderRadius.all(Radius.circular(18));

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final content = Padding(padding: padding, child: child);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: _radius,
          boxShadow: [
            BoxShadow(
              color: colors.cardShadow,
              offset: const Offset(0, 1),
              blurRadius: 2,
            ),
            BoxShadow(
              color: colors.cardShadow.withValues(
                alpha: colors.cardShadow.a * 0.6,
              ),
              offset: const Offset(0, 4),
              blurRadius: 14,
            ),
          ],
        ),
        child: Material(
          color: colors.card,
          borderRadius: _radius,
          clipBehavior: Clip.antiAlias,
          child: onTap == null
              ? SizedBox(width: double.infinity, child: content)
              : InkWell(onTap: onTap, child: content),
        ),
      ),
    );
  }
}

/// Заглавие на карта, по желание с цветна икона.
class CardTitle extends StatelessWidget {
  const CardTitle(
    this.text, {
    super.key,
    this.icon,
    this.tone = BadgeTone.blue,
  });

  final String text;
  final IconData? icon;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        if (icon case final icon?) ...[
          IconBadge(icon, tone, size: 32),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Semantics(
            header: true,
            child: Text(text, style: Theme.of(context).textTheme.titleMedium),
          ),
        ),
      ],
    ),
  );
}

/// Заглавие на раздел направо върху фона, по желание с пояснение.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.hint, this.first = false});

  final String text;
  final String? hint;

  /// Първият раздел на екрана е без разстояние отгоре.
  final bool first;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: first ? 0 : 20, bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(text, style: Theme.of(context).textTheme.titleMedium),
        ),
        if (hint case final hint?) ...[const SizedBox(height: 6), Hint(hint)],
      ],
    ),
  );
}

/// Приглушен помощен текст.
class Hint extends StatelessWidget {
  const Hint(this.text, {super.key, this.textAlign});

  final String text;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: textAlign,
    style: Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: AppColors.of(context).muted),
  );
}

/// Ред в списък: икона, заглавие, подзаглавие и нещо вдясно.
class AppListRow extends StatelessWidget {
  const AppListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.divider = true,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Черта отгоре; при първия ред се изключва.
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // При едър текст нещото вдясно слиза под заглавието, за да има място.
    final below = isLargeText(context) && trailing is! Icon;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            if (leading case final leading?) ...[
              leading,
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleSmall),
                  if (subtitle case final subtitle?) Hint(subtitle),
                  if (below && trailing != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: trailing,
                    ),
                ],
              ),
            ),
            if (trailing case final trailing? when !below) ...[
              const SizedBox(width: 8),
              trailing,
            ],
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (divider) const Divider(),
        if (onTap == null)
          row
        else
          Semantics(
            button: true,
            child: InkWell(onTap: onTap, child: row),
          ),
      ],
    );
  }
}

/// Червено каре за важно предупреждение.
class NoticeBox extends StatelessWidget {
  const NoticeBox({super.key, required this.title, this.body});

  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final style = Theme.of(context).textTheme.bodyMedium;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.dangerSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: title,
              style: TextStyle(
                color: colors.danger,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (body case final body?) TextSpan(text: ' $body'),
          ],
        ),
        style: style,
      ),
    );
  }
}
