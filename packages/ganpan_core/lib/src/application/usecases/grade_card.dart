import '../../domain/study/review.dart';
import '../../domain/study/round.dart';
import '../../domain/study/study_card.dart';
import '../ports/review_scheduler.dart';
import '../ports/study_repository.dart';
import '../ports/system.dart';

final class GradeResult {
  const GradeResult(this.round, this.logId);

  final Round round;

  /// 되돌리기에 쓸 기록 id.
  final String logId;
}

/// 현재 카드 채점(설계서 5장). 기록 추가·상태 갱신·회차 저장을 한 트랜잭션에서 한다.
final class GradeCard {
  const GradeCard({
    required this.study,
    required this.scheduler,
    required this.clock,
    required this.ids,
    required this.random,
  });

  final StudyRepository study;
  final ReviewScheduler scheduler;
  final Clock clock;
  final IdGenerator ids;
  final RandomSource random;

  Future<GradeResult> call(Round round, Rating rating) async {
    final entryId = round.current;
    if (entryId == null) throw StateError('끝난 회차는 채점할 수 없다');
    final now = clock.now();
    final logId = ids.newId();
    return study.transaction(() async {
      final prev = await study.state(entryId) ?? scheduler.initial(entryId, now);
      final next = scheduler.next(prev, rating, now);
      await study.appendLog(
          ReviewLog(id: logId, entryId: entryId, rating: rating, reviewedAt: now, roundId: round.id));
      await study.putState(next);
      if (await study.card(entryId) == null) {
        await study.upsertCard(StudyCard(entryId: entryId, updatedAt: now)); // 지연 생성
      }
      final graded = round.grade(rating, random.nextInt);
      await study.saveRound(graded);
      return GradeResult(graded, logId);
    });
  }
}
