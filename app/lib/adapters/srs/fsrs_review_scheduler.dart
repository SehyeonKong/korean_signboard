import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:ganpan_core/ganpan_core.dart';

/// `fsrs` 패키지를 감싼 ReviewScheduler(설계서 6.4).
/// again·good만 쓰고, desired retention 0.9, 최대 간격 365일.
/// replay가 순차 계산과 같아야 하므로 퍼징(난수)은 끈다.
final class FsrsReviewScheduler with ReplayByFold implements ReviewScheduler {
  FsrsReviewScheduler()
      : _scheduler = fsrs.Scheduler(desiredRetention: 0.9, maximumInterval: 365, enableFuzzing: false);

  final fsrs.Scheduler _scheduler;

  @override
  ReviewState initial(String entryId, DateTime now) =>
      ReviewState(entryId: entryId, phase: SrsPhase.fresh, due: now.toUtc());

  @override
  ReviewState next(ReviewState s, Rating r, DateTime now) {
    final before = fsrs.Card(
      cardId: 0,
      state: switch (s.phase) {
        SrsPhase.fresh || SrsPhase.learning => fsrs.State.learning,
        SrsPhase.review => fsrs.State.review,
        SrsPhase.relearning => fsrs.State.relearning,
      },
      step: s.phase == SrsPhase.fresh ? 0 : s.step,
      stability: s.stability,
      difficulty: s.difficulty,
      due: s.due.toUtc(),
      lastReview: s.lastReview?.toUtc(),
    );
    final (:card, reviewLog: _) = _scheduler.reviewCard(
      before,
      r == Rating.good ? fsrs.Rating.good : fsrs.Rating.again,
      reviewDateTime: now.toUtc(),
    );
    return ReviewState(
      entryId: s.entryId,
      phase: switch (card.state) {
        fsrs.State.learning => SrsPhase.learning,
        fsrs.State.review => SrsPhase.review,
        fsrs.State.relearning => SrsPhase.relearning,
      },
      stability: card.stability,
      difficulty: card.difficulty,
      step: card.step,
      due: card.due,
      reps: s.reps + 1,
      lapses: s.lapses + (r == Rating.again && s.phase == SrsPhase.review ? 1 : 0),
      lastReview: now.toUtc(),
    );
  }

  /// '이미 앎': 복습 단계, 안정도 = 간격(일)(FSRS에서 R = 0.9가 되는 시간), 중간 난이도.
  @override
  ReviewState assumeKnown(String entryId, DateTime now, Duration interval) => ReviewState(
        entryId: entryId,
        phase: SrsPhase.review,
        stability: interval.inHours / 24,
        difficulty: 5,
        due: now.toUtc().add(interval),
        lastReview: now.toUtc(),
      );
}
