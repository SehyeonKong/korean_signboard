import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/adapters/db/database.dart';
import 'package:ganpan/adapters/db/drift_settings_repository.dart';
import 'package:ganpan/adapters/db/drift_study_repository.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../../../packages/ganpan_core/test/contracts/study_repository_contract.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late GanpanDatabase db;

  studyRepositoryContract(
    'DriftStudyRepository',
    () async => DriftStudyRepository(db = GanpanDatabase(NativeDatabase.memory())),
    tearDownRepo: () => db.close(),
  );

  group('DriftSettingsRepository', () {
    setUp(() => db = GanpanDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('처음엔 기본값', () async {
      expect(await DriftSettingsRepository(db).load(), const Settings());
    });

    test('학습 범위와 화면 테마를 저장한다', () async {
      final repo = DriftSettingsRepository(db);
      const s = Settings(
          studyScope: ScopeCategory('food'), themeMode: AppThemeMode.dark, autoPlay: false, deviceVoiceNoticeShown: true);
      await repo.save(s);
      expect(await repo.load(), s);
    });
  });

  test('밀리초·UTC를 그대로 지킨다', () async {
    db = GanpanDatabase(NativeDatabase.memory());
    final repo = DriftStudyRepository(db);
    final t = DateTime.utc(2026, 10, 21, 9, 30, 15, 123, 456);
    await repo.putState(ReviewState(entryId: 'a', phase: SrsPhase.learning, due: t, step: 1));
    final back = (await repo.state('a'))!;
    expect(back.due, t);
    expect(back.due.isUtc, isTrue);
    await db.close();
  });
}
