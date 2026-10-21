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

  @override
  Future<T> transaction<T>(Future<T> Function() body) async {
    final snap = (Map.of(_cards), Map.of(_states), List.of(_logs), _open, _trip, _profile);
    try {
      return await body();
    } catch (_) {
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
    if (_open?.id == roundId) _open = null;
  }

  @override
  Future<TripProgress?> trip() async => _trip;

  @override
  Future<void> saveTrip(TripProgress t) async => _trip = t;

  @override
  Future<Profile> profile() async => _profile;

  @override
  Future<void> saveProfile(Profile p) async => _profile = p;
}
