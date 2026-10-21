enum Rating { again, good }

/// fresh = 아직 한 번도 채점하지 않음.
enum SrsPhase { fresh, learning, review, relearning }

/// 복습 상태. 복습 기록(ReviewLog)에서 다시 계산할 수 있는 캐시다(PRD 7.3).
final class ReviewState {
  const ReviewState({
    required this.entryId,
    required this.phase,
    this.stability,
    this.difficulty,
    this.step,
    required this.due,
    this.reps = 0,
    this.lapses = 0,
    this.lastReview,
  });

  final String entryId;
  final SrsPhase phase;
  final double? stability;
  final double? difficulty;

  /// learning·relearning 단계의 몇 번째 단계인지(FSRS). review면 null.
  final int? step;
  final DateTime due;
  final int reps;
  final int lapses;
  final DateTime? lastReview;

  bool isDue(DateTime now) => !due.isAfter(now);

  ReviewState copyWith({
    SrsPhase? phase,
    double? stability,
    double? difficulty,
    int? Function()? step,
    DateTime? due,
    int? reps,
    int? lapses,
    DateTime? lastReview,
  }) =>
      ReviewState(
        entryId: entryId,
        phase: phase ?? this.phase,
        stability: stability ?? this.stability,
        difficulty: difficulty ?? this.difficulty,
        step: step == null ? this.step : step(),
        due: due ?? this.due,
        reps: reps ?? this.reps,
        lapses: lapses ?? this.lapses,
        lastReview: lastReview ?? this.lastReview,
      );

  @override
  bool operator ==(Object other) =>
      other is ReviewState &&
      other.entryId == entryId &&
      other.phase == phase &&
      other.stability == stability &&
      other.difficulty == difficulty &&
      other.step == step &&
      other.due == due &&
      other.reps == reps &&
      other.lapses == lapses &&
      other.lastReview == lastReview;

  @override
  int get hashCode => Object.hash(entryId, phase, stability, difficulty, step, due, reps, lapses, lastReview);

  @override
  String toString() => 'ReviewState($entryId, ${phase.name}, due $due, reps $reps, lapses $lapses)';
}

/// 채점 기록. 추가 전용이고, 되돌리기는 undone = true로 표시한다.
final class ReviewLog {
  const ReviewLog({
    required this.id,
    required this.entryId,
    required this.rating,
    required this.reviewedAt,
    required this.roundId,
    this.undone = false,
  });

  final String id;
  final String entryId;
  final Rating rating;
  final DateTime reviewedAt;
  final String roundId;
  final bool undone;

  ReviewLog markUndone() =>
      ReviewLog(id: id, entryId: entryId, rating: rating, reviewedAt: reviewedAt, roundId: roundId, undone: true);
}
