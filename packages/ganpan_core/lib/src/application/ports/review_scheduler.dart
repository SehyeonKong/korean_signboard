import '../../domain/study/review.dart';

abstract interface class ReviewScheduler {
  ReviewState initial(String entryId, DateTime now);
  ReviewState next(ReviewState s, Rating r, DateTime now);

  /// '이미 앎'으로 시작하는 상태(복습 단계, now + interval에 만기, 기록 없음). PRD FR-ONBOARD-04.
  ReviewState assumeKnown(String entryId, DateTime now, Duration interval);

  /// 기록으로 상태를 다시 만든다. undone 기록은 건너뛴다.
  ReviewState replay(String entryId, List<ReviewLog> logs, DateTime createdAt);
}

/// replay의 기본 구현: 순서대로 next를 접는다.
mixin ReplayByFold implements ReviewScheduler {
  @override
  ReviewState replay(String entryId, List<ReviewLog> logs, DateTime createdAt) {
    final sorted = logs.where((l) => !l.undone).toList()..sort((a, b) => a.reviewedAt.compareTo(b.reviewedAt));
    return sorted.fold(initial(entryId, createdAt), (s, l) => next(s, l.rating, l.reviewedAt));
  }
}
