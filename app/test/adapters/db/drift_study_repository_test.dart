import 'dart:io';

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
          studyScope: ScopeCategory('food'),
          themeMode: AppThemeMode.dark,
          autoPlay: false,
          deviceVoiceNoticeShown: true,
          dataSaver: true,
          uiLanguage: 'zh-Hans',
          stableMs: 800);
      await repo.save(s);
      expect(await repo.load(), s);
    });
  });

  test('v1 DB를 v3로 올리면 M3·통계 테이블이 생기고 기존 데이터는 그대로', () async {
    final dir = await Directory.systemTemp.createTemp('ganpan_db');
    final file = File('${dir.path}/ganpan.sqlite');
    final t = DateTime.utc(2026, 10, 26);
    var v1 = GanpanDatabase(NativeDatabase(file));
    await DriftStudyRepository(v1).upsertCard(StudyCard(entryId: 'a', favorite: true, updatedAt: t));
    // v1 상태로 되돌린다: M3 테이블을 지우고 버전 1로.
    for (final name in ['card_images', 'image_assets', 'priority_queue', 'quiz_logs', 'unknown_signs', 'counters']) {
      await v1.customStatement('DROP TABLE $name');
    }
    await v1.customStatement('PRAGMA user_version = 1');
    await v1.close();

    final v2 = GanpanDatabase(NativeDatabase(file));
    final repo = DriftStudyRepository(v2);
    expect((await repo.card('a'))!.favorite, isTrue);
    await repo.addPriority('a', t);
    await repo.putUnknown(UnknownSign(id: 'n', rawText: 'x', normalized: 'x', savedAt: t));
    expect(await repo.priority(), ['a']);
    expect(await repo.unknowns(), hasLength(1));
    await repo.bumpCounter('c');
    expect(await repo.counters(), {'c': 1});
    await v2.close();
    v1 = v2;
    await dir.delete(recursive: true);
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
