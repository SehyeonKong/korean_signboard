import '../deck/deck_records.dart';

/// Auto Backup 예산(설계서 3.8, FR-BACKUP-02). 앱 데이터가 25MB를 넘으면 Android가 백업을 통째로 건너뛰므로,
/// 사용자 사진 백업 폴더를 [budgetBytes] 이하로 유지한다(나머지 10MB는 DB·설정 몫). 넘으면 오래된 사진부터 로컬로.
abstract final class BackupBudgetPolicy {
  static const budgetBytes = 15 * 1000 * 1000;

  /// 로컬 폴더로 옮길 사진 id(오래된 순).
  static List<String> toMove(List<StoredFile> files, {int budget = budgetBytes}) {
    final backup = [for (final f in files) if (f.inBackup) f]
      ..sort((a, b) => a.addedAt.compareTo(b.addedAt) != 0 ? a.addedAt.compareTo(b.addedAt) : a.id.compareTo(b.id));
    var total = backup.fold<int>(0, (s, f) => s + f.sizeBytes);
    final out = <String>[];
    for (final f in backup) {
      if (total <= budget) break;
      out.add(f.id);
      total -= f.sizeBytes;
    }
    return out;
  }
}

/// 설정의 백업 상태(FR-BACKUP-02).
final class BackupStatus {
  const BackupStatus({required this.inBackup, required this.local, required this.backupBytes});

  final int inBackup;
  final int local;
  final int backupBytes;
}
