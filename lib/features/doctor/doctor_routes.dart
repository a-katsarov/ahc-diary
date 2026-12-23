// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:go_router/go_router.dart';

import '../backup/import_page.dart';
import 'doctor_page.dart';
import 'patient_page.dart';

abstract final class DoctorRoutes {
  static const patients = '/doctor';
  static const import = '/doctor/import';
  static String patient(String id) => '/doctor/patient/$id';
}

final doctorRoutes = <RouteBase>[
  GoRoute(
    path: DoctorRoutes.patients,
    builder: (context, state) => const DoctorPage(),
  ),
  GoRoute(
    path: DoctorRoutes.import,
    builder: (context, state) => const ImportPage(asPatient: true),
  ),
  GoRoute(
    path: '/doctor/patient/:id',
    builder: (context, state) =>
        PatientPage(patientId: state.pathParameters['id']!),
  ),
];
