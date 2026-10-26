import '../../domain/deck/deck_records.dart';
import '../../domain/dictionary/image_asset.dart';
import '../../domain/stats/stats.dart';
import '../../domain/study/review.dart';
import '../../domain/study/round.dart';
import '../../domain/study/study_card.dart';
import '../../domain/study/visit_experience.dart';
import '../../domain/trip/trip_progress.dart';

/// 학습 데이터 저장소(설계서 4장).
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

  // ---- 덱·사진(M3) ----

  /// 그 카드의 사진(추가 순).
  Future<List<CardImage>> cardImages(String entryId);

  /// 사진이 있는 모든 카드 → 사진 목록(추가 순).
  Future<Map<String, List<CardImage>>> allCardImages();
  Future<void> addCardImage(CardImage image);
  Future<void> removeCardImage(String entryId, String imageId);

  /// 사용자 사진 메타데이터(PRD 7.3 image_assets, source = user).
  Future<ImageAsset?> userImage(String id);
  Future<void> putUserImage(ImageAsset asset);
  Future<void> deleteUserImage(String id);

  /// 다음 회차 맨 앞에 둘 카드(퀴즈에서 틀린 뒤 추가, FR-SRS-04). 추가 순, 중복 없음.
  Future<List<String>> priority();
  Future<void> addPriority(String entryId, DateTime at);
  Future<void> removePriority(Iterable<String> entryIds);

  // ---- 퀴즈·미등록 간판(M3) ----

  Future<void> appendQuizLog(QuizLog log);
  Future<List<QuizLog>> quizLogs();

  /// 같은 id면 덮어쓴다.
  Future<void> putUnknown(UnknownSign sign);

  /// 저장 순서.
  Future<List<UnknownSign>> unknowns();
  Future<void> deleteUnknown(String id);

  // ---- 통계(D61) ----

  /// 닫힌 회차(번호 순).
  Future<List<RoundRecord>> rounds();
  Future<void> bumpCounter(String key, {int by = 1});
  Future<Map<String, int>> counters();
}
