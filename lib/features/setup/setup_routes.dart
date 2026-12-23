// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../widgets/widgets.dart';
import '../today/today_routes.dart';
import 'setup_page.dart';

abstract final class SetupRoutes {
  static String of(String childId) => '/setup/$childId';
}

final setupRoutes = <RouteBase>[
  GoRoute(
    path: '/setup/:childId',
    builder: (context, state) =>
        SetupPage(childId: state.pathParameters['childId']!),
  ),
];

/// Отваря настройката над „Днес“: излизането от нея винаги е там.
Future<void> openSetup(GoRouter router, String childId) async {
  router.go(TodayRoutes.today);
  WidgetsBinding.instance
    ..addPostFrameCallback((_) => router.push(SetupRoutes.of(childId)))
    ..scheduleFrame();
}

/// „Стъпка 3 от 8“ с лента. Екранният четец чува само текста.
class SetupProgressLine extends StatelessWidget {
  const SetupProgressLine({super.key, required this.step, required this.total});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        liveRegion: true,
        child: Hint(context.l10n.setupStep(step, total)),
      ),
      const SizedBox(height: 6),
      ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: step / total,
            minHeight: 10,
            color: AppColors.of(context).badge(BadgeTone.blue),
          ),
        ),
      ),
      const SizedBox(height: 12),
    ],
  );
}
