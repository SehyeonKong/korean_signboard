import 'package:ganpan_core/ganpan_core.dart';

/// SRS를 단순화한 가짜(회차 로직 테스트용).
/// good: 1, 2, 4, 8 … 일. again: 10분 뒤, 복습 단계였으면 lapses +1·relearning.
final class FixedIntervalScheduler with ReplayByFold implements ReviewScheduler {
  FixedIntervalScheduler();

  @override
  ReviewState initial(String entryId, DateTime now) =>
      ReviewState(entryId: entryId, phase: SrsPhase.fresh, due: now);

  @override
  ReviewState next(ReviewState s, Rating r, DateTime now) {
    switch (r) {
      case Rating.good:
        final prev = s.lastReview == null || s.phase != SrsPhase.review ? 0 : s.due.difference(s.lastReview!).inDays;
        final days = prev == 0 ? 1 : prev * 2;
        return s.copyWith(
          phase: SrsPhase.review,
          step: () => null,
          due: now.add(Duration(days: days)),
          reps: s.reps + 1,
          lastReview: now,
        );
      case Rating.again:
        final wasReview = s.phase == SrsPhase.review;
        return s.copyWith(
          phase: wasReview ? SrsPhase.relearning : SrsPhase.learning,
          step: () => 0,
          due: now.add(const Duration(minutes: 10)),
          reps: s.reps + 1,
          lapses: s.lapses + (wasReview ? 1 : 0),
          lastReview: now,
        );
    }
  }

  @override
  ReviewState assumeKnown(String entryId, DateTime now, Duration interval) =>
      ReviewState(entryId: entryId, phase: SrsPhase.review, due: now.add(interval), lastReview: now);
}
