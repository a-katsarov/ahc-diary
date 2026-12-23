// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:material_ui/material_ui.dart';

import '../app/theme/app_colors.dart';
import 'app_card.dart';
import 'app_page.dart';

/// Главният бутон на екрана, един на екран.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: DecoratedBox(
        decoration: const ShapeDecoration(
          shape: StadiumBorder(),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppColors.primaryGradient,
          ),
        ),
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            backgroundColor: Colors.transparent,
            disabledForegroundColor: Colors.white,
            foregroundColor: Colors.white,
            side: BorderSide.none,
          ),
          child: _ButtonContent(label: label, icon: icon),
        ),
      ),
    ),
  );
}

/// Второстепенен бутон с контур. С [danger] е червен.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.danger = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool danger;

  /// На цялата ширина или колкото надписа.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.of(context).danger;
    return Padding(
      padding: EdgeInsets.only(bottom: expand ? 10 : 0),
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: expand ? const Size.fromHeight(48) : null,
          foregroundColor: danger ? color : null,
          side: danger ? BorderSide(color: color) : null,
        ),
        child: _ButtonContent(label: label, icon: icon),
      ),
    );
  }
}

/// Малко зелено хапче, например „Попълни“ в карта.
class PillLabel extends StatelessWidget {
  const PillLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: ShapeDecoration(
      shape: const StadiumBorder(),
      color: AppColors.of(context).strongBadge(BadgeTone.green),
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
    ),
  );
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({required this.label, required this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (icon case final icon?) ...[
        Icon(icon, size: 22),
        const SizedBox(width: 8),
      ],
      Flexible(child: Text(label, textAlign: TextAlign.center)),
    ],
  );
}

/// Големият червен бутон от „Днес“.
class BigActionButton extends StatefulWidget {
  const BigActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.detail,
    this.trailing,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  /// Втори ред, например видът на текущия пристъп.
  final String? detail;

  /// Вдясно, например таймерът.
  final Widget? trailing;

  @override
  State<BigActionButton> createState() => _BigActionButtonState();
}

class _BigActionButtonState extends State<BigActionButton>
    with SingleTickerProviderStateMixin {
  // Три пулса при отваряне, не безкрайно мигане.
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.value = 1;
    } else if (!_pulse.isAnimating && _pulse.value == 0) {
      _pulse.repeat(count: 3);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const radius = BorderRadius.all(Radius.circular(28));
    final icon = AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) =>
          CustomPaint(painter: _PulsePainter(_pulse.value), child: child),
      child: Container(
        width: 64,
        height: 64,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
        child: Icon(
          widget.icon,
          size: 34,
          color: AppColors.actionGradient.last,
        ),
      ),
    );
    final label = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: text.headlineMedium?.copyWith(color: Colors.white),
        ),
        if (widget.detail case final detail?)
          Text(detail, style: text.bodyLarge?.copyWith(color: Colors.white)),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        elevation: 4,
        shadowColor: AppColors.actionGradient.last,
        child: Ink(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: AppColors.actionGradient,
            ),
          ),
          child: InkWell(
            onTap: widget.onPressed,
            child: CustomPaint(
              painter: const _ActionBandsPainter(),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 112),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 16,
                  ),
                  child: isLargeText(context)
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            icon,
                            const SizedBox(height: 12),
                            label,
                            ?widget.trailing,
                          ],
                        )
                      : Row(
                          children: [
                            icon,
                            const SizedBox(width: 18),
                            Expanded(child: label),
                            ?widget.trailing,
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionBandsPainter extends CustomPainter {
  const _ActionBandsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    paintDiagonalBand(
      canvas,
      size,
      from: 0.74,
      to: 0.83,
      color: const Color(0x26FFFFFF),
    );
    paintDiagonalBand(
      canvas,
      size,
      from: 0.87,
      to: 1.2,
      color: const Color(0x7365151C),
    );
  }

  @override
  bool shouldRepaint(_ActionBandsPainter old) => false;
}

class _PulsePainter extends CustomPainter {
  const _PulsePainter(this.value);

  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    if (value <= 0 || value >= 1) return;
    canvas.drawCircle(
      size.center(Offset.zero),
      size.width / 2 + 16 * value,
      Paint()..color = Colors.white.withValues(alpha: 0.5 * (1 - value)),
    );
  }

  @override
  bool shouldRepaint(_PulsePainter old) => old.value != value;
}
