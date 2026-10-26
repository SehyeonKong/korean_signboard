import '../../domain/backup/backup_budget_policy.dart';
import '../ports/image_store.dart';

/// 앱 시작과 사진 추가 뒤에 실행(설계서 5장). 옮긴 수를 돌려준다.
final class EnforceBackupBudget {
  const EnforceBackupBudget(this.images, {this.budget = BackupBudgetPolicy.budgetBytes});

  final ImageStore images;
  final int budget;

  Future<int> call() async {
    final ids = BackupBudgetPolicy.toMove(await images.userFiles(), budget: budget);
    if (ids.isNotEmpty) await images.moveToLocal(ids);
    return ids.length;
  }
}

final class GetBackupStatus {
  const GetBackupStatus(this.images);

  final ImageStore images;

  Future<BackupStatus> call() async {
    final files = await images.userFiles();
    final backup = [for (final f in files) if (f.inBackup) f];
    return BackupStatus(
      inBackup: backup.length,
      local: files.length - backup.length,
      backupBytes: backup.fold(0, (s, f) => s + f.sizeBytes),
    );
  }
}
