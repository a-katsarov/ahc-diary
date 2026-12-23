// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/repositories/observations_repository.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/backup/backup_providers.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:drift/drift.dart' show Value;

import '../../data/backup/backup_support.dart';
import '../../support/pump_app.dart';
import '../backup/backup_fakes.dart';

const videoName = '01900000-0000-7000-8000-000000000042.vid';

/// Телефонът на родител с няколко пристъпа и едно видео, измислени.
Future<({Phone phone, String childId})> parentPhone({
  String name = 'child-1',
}) async {
  Phone.now = DateTime.utc(2026, 12, 20, 8);
  final phone = Phone('мама')..undo = MemoryUndoStore();
  final childId = await phone.addChild(name);
  await phone.children.patch(
    childId,
    const ChildrenCompanion(variant: Value('ATP1A3')),
  );
  for (final day in [12, 15, 18]) {
    final start = DateTime.utc(2026, 12, day, 15);
    final episode = await phone.addEpisode(childId, start);
    if (day != 18) continue;
    await AttachmentsRepository(phone.db, phone.stamp).add(
      AttachmentsCompanion(
        childId: Value(childId),
        episodeId: Value(episode),
        kind: const Value(AttachmentKind.video),
        fileName: const Value(videoName),
        byteSize: const Value(34000000),
        durationSeconds: const Value(65),
        takenAt: Value(start),
        takenAtOffset: const Value(120),
      ),
    );
  }
  await phone.addPlanItem(childId);
  await phone.entries.save(
    childId,
    Day(2026, 12, 19),
    const DayEntriesCompanion(episodeStatus: Value(EpisodeDayStatus.none)),
  );
  return (phone: phone, childId: childId);
}

/// Всички полета на спешната карта, измислени.
Future<void> fillEmergency(Phone phone, String childId) async {
  await phone.children.patch(
    childId,
    ChildrenCompanion(
      doNotGive: const Value('Продукт А'),
      doctorPlan: const Value('Примерен план.'),
      doctorPlanChangedOn: Value(Day(2026, 10, 12)),
      allergies: const Value('Прашец'),
      epilepsy: const Value(Answer.yes),
      qtcMs: const Value(410),
      qtcDate: Value(Day(2026, 9, 3)),
      apnea: const Value(Answer.no),
      anaesthesia: const Value('Примерна бележка за упойка'),
      usualEpisode: const Value('Започва с лявата ръка'),
      calming: const Value('Тъмнина и тишина'),
      feeding: const Value('Гъста храна'),
      contactList: const Value([
        EmergencyContact(name: 'д-р Примерова', phone: '0000 000 000'),
      ]),
      contacts: const Value('Първо майката'),
    ),
  );
  final item = await phone.addPlanItem(childId);
  await phone.plan.patch(
    item,
    const PlanItemsCompanion(
      name: Value('Продукт Б'),
      doNotStopAbruptly: Value(true),
    ),
  );
}

extension PatientsOf on TestDiary {
  /// Внася архива направо, без екрана.
  Future<Child> importPatient(Phone parent) async {
    final service = container.read(backupServiceProvider);
    final content = await service.open(await parent.export(), testPassword);
    await service.applyPatient(
      await service.previewPatient(content),
      consentAt: testNow,
    );
    await tester.pumpAndSettle();
    return (await patients()).single;
  }

  Future<List<Child>> patients() async => [
    for (final child
        in await container.read(childrenRepositoryProvider).allWithDeleted())
      if (child.isPatient) child,
  ];
}
