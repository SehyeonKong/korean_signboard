import '../../domain/study/review.dart';
import '../../domain/study/round.dart';
import '../../domain/study/study_card.dart';
import '../../domain/study/visit_experience.dart';
import '../../domain/trip/trip_progress.dart';

/// 학습 데이터 저장소(설계서 4장). 퀴즈·모르는 간판 메서드는 M3에 추가한다.
abstract interface class StudyRepository {
  /// body 안의 쓰기를 원자적으로 반영한다. 예외가 나면 모두 되돌린다.
  Future<T> transaction<T>(Future<T> Function() body);

  Future<StudyCard?> card(String entryId);
  Future<Map<String, StudyCard>> cards();
  Future<void> upsertCard(StudyCard card);

  Future<ReviewState?> state(String entryId);
  Future<Map<String, ReviewState>> states();
  Future<void> putState(ReviewState s);
  Future<void> deleteState(String entryId);

  Future<void> appendLog(ReviewLog log);
  Future<void> markLogUndone(String logId);

  /// 그 항목의 기록(추가 순서, undone 포함).
  Future<List<ReviewLog>> logs(String entryId);

  /// 열린 회차를 저장한다(되돌리기 기록은 저장하지 않는다).
  Future<void> saveRound(Round r);
  Future<Round?> openRound();
  Future<void> closeRound(String roundId, DateTime at);

  /// 여행을 시작하기 전이면 null.
  Future<TripProgress?> trip();
  Future<void> saveTrip(TripProgress t);

  Future<Profile> profile();
  Future<void> saveProfile(Profile p);
}
