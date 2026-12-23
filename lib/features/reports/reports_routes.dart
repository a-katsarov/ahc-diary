// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:go_router/go_router.dart';

import '../../domain/time.dart';
import 'day_page.dart';
import 'doctor_report_page.dart';
import 'reports_page.dart';

abstract final class ReportsRoutes {
  static const reports = '/reports';
  static const doctorReport = '/doctor-report';

  /// Отчетът за дете, което не е избраното, например внесен пациент. Само за
  /// четене: без промяна на записите и без общите архиви.
  static String doctorReportFor(String childId) =>
      Uri(path: doctorReport, queryParameters: {_child: childId}).toString();

  /// Календарът, времевата линия и факторите на внесен пациент.
  static String reportsFor(String childId) =>
      Uri(path: _patientReports, queryParameters: {_child: childId}).toString();

  static const _patientReports = '/patient-reports';

  /// Прегледът на един ден. С [childId] е само за четене, за онова дете.
  static String day(Day day, {String? childId}) => Uri(
    path: '/day/$day',
    queryParameters: childId == null ? null : {_child: childId},
  ).toString();

  static const _child = 'child';
}

/// Разделът „Справки“ от долното меню.
final reportsTabRoutes = <RouteBase>[
  GoRoute(
    path: ReportsRoutes.reports,
    builder: (context, state) => const ReportsPage(),
  ),
];

final reportsRoutes = <RouteBase>[
  GoRoute(
    path: ReportsRoutes._patientReports,
    builder: (context, state) =>
        ReportsPage(childId: state.uri.queryParameters[ReportsRoutes._child]),
  ),
  GoRoute(
    path: ReportsRoutes.doctorReport,
    builder: (context, state) => DoctorReportPage(
      childId: state.uri.queryParameters[ReportsRoutes._child],
    ),
  ),
  GoRoute(
    path: '/day/:day',
    builder: (context, state) => DayPage(
      day: Day.parse(state.pathParameters['day']!),
      childId: state.uri.queryParameters[ReportsRoutes._child],
    ),
  ),
];
