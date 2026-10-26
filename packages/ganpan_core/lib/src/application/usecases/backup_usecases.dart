import '../../domain/backup/backup_budget_policy.dart';
import '../ports/image_store.dart';
import '../ports/study_repository.dart';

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

/// 백업 복원 뒤 처음 실행(설계서 6.6): local 폴더 사진은 백업에 없어서 DB만 돌아온다. 파일이 없는 사진의
/// 카드 연결·메타데이터·미등록 간판 사진 칸을 지운다. 지운 사진 수를 돌려준다. 앱 시작 때 실행.
final class PruneMissingPhotos {
  const PruneMissingPhotos({required this.study, required this.images});

  final StudyRepository study;
  final ImageStore images;

  Future<int> call() async {
    final present = {for (final f in await images.userFiles()) f.id};
    final missing = <String>{};
    await study.transaction(() async {
      for (final list in (await study.allCardImages()).values) {
        for (final ci in list) {
          if (present.contains(ci.imageId)) continue;
          await study.removeCardImage(ci.entryId, ci.imageId);
          missing.add(ci.imageId);
        }
      }
      for (final u in await study.unknowns()) {
        final id = u.imageId;
        if (id == null || present.contains(id)) continue;
        await study.putUnknown(u.copyWith(imageId: () => null));
        missing.add(id);
      }
      for (final id in missing) {
        await study.deleteUserImage(id);
      }
    });
    return missing.length;
  }
}
