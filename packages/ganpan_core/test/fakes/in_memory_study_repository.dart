import 'package:ganpan_core/ganpan_core.dart';

/// StudyRepository 인메모리 구현. 트랜잭션은 스냅샷으로 되돌린다.
final class InMemoryStudyRepository implements StudyRepository {
  InMemoryStudyRepository();

  final _cards = <String, StudyCard>{};
  final _states = <String, ReviewState>{};
  var _logs = <ReviewLog>[];
  Round? _open;
  TripProgress? _trip;
  var _profile = const Profile();
  var _images = <CardImage>[];
  final _userImages = <String, ImageAsset>{};
  var _priority = <String>[];
  var _quiz = <QuizLog>[];
  var _unknowns = <UnknownSign>[];
  var _closed = <RoundRecord>[];
  final _counters = <String, int>{};

  /// 다음 addCardImage를 실패시킨다(트랜잭션 되돌리기 시험).
  bool failNextCardImage = false;

  @override
  Future<T> transaction<T>(Future<T> Function() body) async {
    final snap = (Map.of(_cards), Map.of(_states), List.of(_logs), _open, _trip, _profile);
    final snap2 = (List.of(_images), Map.of(_userImages), List.of(_priority), List.of(_quiz), List.of(_unknowns));
    try {
      return await body();
    } catch (_) {
      _images = snap2.$1;
      _userImages
        ..clear()
        ..addAll(snap2.$2);
      _priority = snap2.$3;
      _quiz = snap2.$4;
      _unknowns = snap2.$5;
      _cards
        ..clear()
        ..addAll(snap.$1);
      _states
        ..clear()
        ..addAll(snap.$2);
      _logs = snap.$3;
      _open = snap.$4;
      _trip = snap.$5;
      _profile = snap.$6;
      rethrow;
    }
  }

  @override
  Future<StudyCard?> card(String entryId) async => _cards[entryId];

  @override
  Future<Map<String, StudyCard>> cards() async => Map.unmodifiable(_cards);

  @override
  Future<void> upsertCard(StudyCard card) async => _cards[card.entryId] = card;

  @override
  Future<ReviewState?> state(String entryId) async => _states[entryId];

  @override
  Future<Map<String, ReviewState>> states() async => Map.unmodifiable(_states);

  @override
  Future<void> putState(ReviewState s) async => _states[s.entryId] = s;

  @override
  Future<void> deleteState(String entryId) async => _states.remove(entryId);

  @override
  Future<void> appendLog(ReviewLog log) async => _logs.add(log);

  @override
  Future<void> markLogUndone(String logId) async {
    _logs = [for (final l in _logs) l.id == logId ? l.markUndone() : l];
  }

  @override
  Future<List<ReviewLog>> logs(String entryId) async => [for (final l in _logs) if (l.entryId == entryId) l];

  @override
  Future<void> saveRound(Round r) async => _open = Round.restore(
        id: r.id,
        no: r.no,
        stopId: r.stopId,
        queue: r.queue,
        entryIds: r.entryIds,
        done: r.done,
        firstPass: r.firstPass,
      );

  // 저장한 회차는 되돌리기 기록이 없지만, 같은 실행 안에서는 원본을 그대로 돌려줘도 된다.
  @override
  Future<Round?> openRound() async => _open;

  @override
  Future<void> closeRound(String roundId, DateTime at) async {
    final open = _open;
    if (open?.id != roundId || open == null) return;
    _closed = [..._closed, RoundRecord(id: open.id, no: open.no, completed: open.isFinished)];
    _open = null;
  }

  @override
  Future<TripProgress?> trip() async => _trip;

  @override
  Future<void> saveTrip(TripProgress t) async => _trip = t;

  @override
  Future<Profile> profile() async => _profile;

  @override
  Future<void> saveProfile(Profile p) async => _profile = p;

  @override
  Future<List<CardImage>> cardImages(String entryId) async => [for (final i in _images) if (i.entryId == entryId) i];

  @override
  Future<Map<String, List<CardImage>>> allCardImages() async {
    final out = <String, List<CardImage>>{};
    for (final i in _images) {
      (out[i.entryId] ??= []).add(i);
    }
    return out;
  }

  @override
  Future<void> addCardImage(CardImage image) async {
    if (failNextCardImage) {
      failNextCardImage = false;
      throw StateError('db');
    }
    _images.add(image);
  }

  @override
  Future<void> removeCardImage(String entryId, String imageId) async =>
      _images.removeWhere((i) => i.entryId == entryId && i.imageId == imageId);

  @override
  Future<ImageAsset?> userImage(String id) async => _userImages[id];

  @override
  Future<void> putUserImage(ImageAsset asset) async => _userImages[asset.id] = asset;

  @override
  Future<void> deleteUserImage(String id) async => _userImages.remove(id);

  @override
  Future<List<String>> priority() async => List.unmodifiable(_priority);

  @override
  Future<void> addPriority(String entryId, DateTime at) async {
    if (!_priority.contains(entryId)) _priority.add(entryId);
  }

  @override
  Future<void> removePriority(Iterable<String> entryIds) async {
    final drop = entryIds.toSet();
    _priority = [for (final id in _priority) if (!drop.contains(id)) id];
  }

  @override
  Future<void> appendQuizLog(QuizLog log) async => _quiz.add(log);

  @override
  Future<List<QuizLog>> quizLogs() async => List.unmodifiable(_quiz);

  @override
  Future<void> putUnknown(UnknownSign sign) async {
    final i = _unknowns.indexWhere((u) => u.id == sign.id);
    if (i < 0) {
      _unknowns.add(sign);
    } else {
      _unknowns[i] = sign;
    }
  }

  @override
  Future<List<UnknownSign>> unknowns() async => List.unmodifiable(_unknowns);

  @override
  Future<void> deleteUnknown(String id) async => _unknowns.removeWhere((u) => u.id == id);

  @override
  Future<List<RoundRecord>> rounds() async => [..._closed]..sort((a, b) => a.no.compareTo(b.no));

  @override
  Future<void> bumpCounter(String key, {int by = 1}) async => _counters[key] = (_counters[key] ?? 0) + by;

  @override
  Future<Map<String, int>> counters() async => Map.unmodifiable(_counters);
}
