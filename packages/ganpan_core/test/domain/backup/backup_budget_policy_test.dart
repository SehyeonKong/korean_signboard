import 'dart:typed_data';

import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

import '../../fakes/fakes.dart';

StoredFile _f(String id, int kb, int day, {bool backup = true}) =>
    StoredFile(id: id, sizeBytes: kb * 1000, addedAt: DateTime.utc(2026, 11, day), inBackup: backup);

void main() {
  group('BackupBudgetPolicy', () {
    test('예산 이하면 그대로', () {
      expect(BackupBudgetPolicy.toMove([_f('a', 100, 1), _f('b', 100, 2)], budget: 200 * 1000), isEmpty);
    });
    test('넘으면 오래된 것부터 예산 아래로 될 때까지', () {
      final files = [_f('new', 100, 5), _f('old', 100, 1), _f('mid', 100, 3)];
      expect(BackupBudgetPolicy.toMove(files, budget: 150 * 1000), ['old', 'mid']);
    });
    test('로컬 폴더 사진은 계산에 넣지 않는다', () {
      final files = [_f('a', 100, 1), _f('l', 900, 0, backup: false)];
      expect(BackupBudgetPolicy.toMove(files, budget: 100 * 1000), isEmpty);
    });
    test('기본 예산 15MB', () {
      final files = [for (var i = 0; i < 160; i++) _f('p$i', 100, 1 + i % 28)];
      expect(BackupBudgetPolicy.toMove(files), hasLength(10));
    });
  });

  test('EnforceBackupBudget·GetBackupStatus', () async {
    var day = 0;
    final store = InMemoryImageStore(now: () => DateTime.utc(2026, 11, 1 + day++));
    for (var i = 0; i < 4; i++) {
      await store.saveUserCrop(Uint8List(100));
    }
    expect(await EnforceBackupBudget(store, budget: 250)(), 2);
    expect(await EnforceBackupBudget(store, budget: 250)(), 0);
    final s = await GetBackupStatus(store)();
    expect((s.inBackup, s.local, s.backupBytes), (2, 2, 200));
    expect((await store.userFiles()).where((f) => !f.inBackup).map((f) => f.id).toSet(), {'img-1', 'img-2'});
  });
}
