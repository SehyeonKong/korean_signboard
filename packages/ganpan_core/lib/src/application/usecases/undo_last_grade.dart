import '../../domain/study/round.dart';
import '../ports/review_scheduler.dart';
import '../ports/study_repository.dart';

/// 마지막 채점 되돌리기(설계서 5장): 기록 undone → replay로 상태 재계산 → 회차 복원.
final class UndoLastGrade {
  const UndoLastGrade({required this.study, required this.scheduler});

  final StudyRepository study;
  final ReviewScheduler scheduler;

  Future<Round> call(Round round, String logId) {
    final restored = round.undo();
    final entryId = restored.current!;
    return study.transaction(() async {
      await study.markLogUndone(logId);
      final logs = await study.logs(entryId);
      if (logs.every((l) => l.undone)) {
        await study.deleteState(entryId); // 처음 본 카드였으면 새 카드로 돌아간다
      } else {
        await study.putState(scheduler.replay(entryId, logs, logs.first.reviewedAt));
      }
      await study.saveRound(restored);
      return restored;
    });
  }
}
