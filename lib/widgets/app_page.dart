// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/l10n.dart';
import '../app/theme/app_colors.dart';
import '../app/theme/app_theme.dart';

/// Рамката на всеки екран: тъмна заглавна част с диагонали и светло
/// съдържание със заоблени горни ъгли.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
    this.header,
    this.headerColor,
    this.bottomBar,
    this.sidePadding = 16,
  });

  final String title;

  /// Съдържанието, едно под друго. Превърта се.
  final List<Widget> children;

  /// Бутони вдясно от заглавието.
  final List<Widget> actions;

  /// Под заглавието, върху тъмния фон: децата, таймерът или раздели.
  final Widget? header;

  /// Друг цвят на заглавната част, например според вида на пристъпа.
  final Color? headerColor;

  /// Закрепени бутони най-долу.
  final Widget? bottomBar;

  /// Отстъпът отляво и отдясно. По-малък е само когато съдържание с фиксиран
  /// брой колони иначе не се събира; останалото си слага разликата само.
  final double sidePadding;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final canPop = Navigator.of(context).canPop();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: headerOverlayStyle,
      child: Scaffold(
        backgroundColor: headerColor ?? colors.headerBottom,
        body: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _HeaderPainter(
                  colors: colors,
                  color: headerColor,
                  rightToLeft: Directionality.of(context) == TextDirection.rtl,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SafeArea(
                  bottom: false,
                  child: DefaultTextStyle.merge(
                    style: const TextStyle(color: Colors.white),
                    child: IconTheme.merge(
                      data: const IconThemeData(color: Colors.white),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _TitleBar(
                            title: title,
                            actions: actions,
                            showBack: canPop,
                          ),
                          ?header,
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                    child: Material(
                      color: colors.background,
                      child: SafeArea(
                        top: false,
                        bottom: bottomBar == null,
                        child: SizedBox.expand(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.fromLTRB(
                              sidePadding,
                              20,
                              sidePadding,
                              24,
                            ),
                            child: _EnterTransition(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: children,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (bottomBar != null)
                  Material(
                    color: colors.card,
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                        child: bottomBar,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TitleBar extends StatelessWidget {
  const _TitleBar({
    required this.title,
    required this.actions,
    required this.showBack,
  });

  final String title;
  final List<Widget> actions;
  final bool showBack;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 64),
    child: Padding(
      padding: EdgeInsetsDirectional.fromSTEB(showBack ? 4 : 16, 8, 8, 8),
      child: Row(
        children: [
          if (showBack)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: IconButton(
                tooltip: context.l10n.commonBack,
                icon: const Icon(Icons.arrow_back),
                color: Colors.white,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          Expanded(
            child: Semantics(
              header: true,
              child: WholeWordTitle(
                title,
                style: Theme.of(context).textTheme.headlineSmall!
                    .copyWith(color: Colors.white),
              ),
            ),
          ),
          ...actions,
        ],
      ),
    ),
  );
}

/// Заглавие, което при едър текст се смалява само колкото най-дългата дума да
/// се събере, вместо да се пречупи по средата.
class WholeWordTitle extends StatelessWidget {
  const WholeWordTitle(
    this.text, {
    super.key,
    required this.style,
    this.textAlign,
  });

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = style.fontSize!;
      final scale = MediaQuery.textScalerOf(context).scale(size) / size;
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: TextScaler.linear(scale),
        // Българските форми на буквите имат друга ширина.
        locale: Localizations.maybeLocaleOf(context),
      )..layout();
      final longest = painter.minIntrinsicWidth + 1;
      painter.dispose();
      final fit = longest > constraints.maxWidth
          ? constraints.maxWidth / longest
          : 1.0;
      return Text(
        text,
        textAlign: textAlign,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        textScaler: TextScaler.linear(scale * fit),
        style: style,
      );
    },
  );
}

/// Диагоналите от мокъпа: linear-gradient(118deg) върху горните 270 dp.
class _HeaderPainter extends CustomPainter {
  const _HeaderPainter({
    required this.colors,
    required this.color,
    required this.rightToLeft,
  });

  final AppColors colors;
  final Color? color;
  final bool rightToLeft;

  static const _height = 270.0;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Rect.fromLTWH(0, 0, size.width, _height);
    if (color == null) {
      canvas.drawRect(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colors.headerTop, colors.headerBottom],
          ).createShader(area),
      );
    }
    canvas
      ..save()
      ..clipRect(area);
    if (rightToLeft) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final wide = color == null
        ? colors.headerBandWide
        : const Color(0x33000000);
    final thin = color == null
        ? colors.headerBandThin
        : const Color(0x2EFFFFFF);
    _band(canvas, area.size, 0.66, 0.74, wide);
    _band(canvas, area.size, 0.74, 0.80, thin);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HeaderPainter old) =>
      old.colors != colors ||
      old.color != color ||
      old.rightToLeft != rightToLeft;
}

/// Лента между две части от CSS градиент под 118 градуса.
void _band(Canvas canvas, Size size, double from, double to, Color color) =>
    paintDiagonalBand(canvas, size, from: from, to: to, color: color);

/// Рисува наклонена лента като `linear-gradient(118deg, …)` в мокъпа.
void paintDiagonalBand(
  Canvas canvas,
  Size size, {
  required double from,
  required double to,
  required Color color,
}) {
  // sin и cos на 118 градуса по посоката на CSS.
  const dx = 0.8829, dy = 0.4695;
  final length = size.width * dx + size.height * dy;
  // Уравнение на границата: (x - cx)*dx + (y - cy)*dy = (t - 0.5) * length.
  double xAt(double t, double y) =>
      size.width / 2 + ((t - 0.5) * length - (y - size.height / 2) * dy) / dx;
  canvas.drawPath(
    Path()
      ..moveTo(xAt(from, 0), 0)
      ..lineTo(xAt(to, 0), 0)
      ..lineTo(xAt(to, size.height), size.height)
      ..lineTo(xAt(from, size.height), size.height)
      ..close(),
    Paint()..color = color,
  );
}

/// Кратко плъзгане при отваряне; изключва се при намалено движение.
class _EnterTransition extends StatelessWidget {
  const _EnterTransition({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
