import 'review.dart';

final class _Snapshot {
  const _Snapshot(this.queue, this.done, this.firstPass);

  final List<String> queue;
  final Set<String> done;
  final Map<String, Rating> firstPass;
}

/// 회차(카드 10장). 불변 값 객체이고 모든 연산이 새 인스턴스를 돌려준다(설계서 3.3).
final class Round {
  const Round._({
    required this.id,
    required this.no,
    required this.stopId,
    required this.queue,
    required this.entryIds,
    required this.done,
    required this.firstPass,
    required List<_Snapshot> history,
  }) : _history = history;

  factory Round.start({required String id, required int no, required String stopId, required List<String> entryIds}) =>
      Round._(
        id: id,
        no: no,
        stopId: stopId,
        queue: List.unmodifiable(entryIds),
        entryIds: List.unmodifiable(entryIds),
        done: const {},
        firstPass: const {},
        history: const [],
      );

  /// 저장소에서 다시 만들 때(되돌리기 기록은 저장하지 않는다).
  factory Round.restore({
    required String id,
    required int no,
    required String stopId,
    required List<String> queue,
    required List<String> entryIds,
    required Set<String> done,
    required Map<String, Rating> firstPass,
  }) =>
      Round._(
        id: id,
        no: no,
        stopId: stopId,
        queue: List.unmodifiable(queue),
        entryIds: List.unmodifiable(entryIds),
        done: Set.unmodifiable(done),
        firstPass: Map.unmodifiable(firstPass),
        history: const [],
      );

  static const maxUndo = 20;

  final String id;

  /// 회차 번호(01, 02 …).
  final int no;
  final String stopId;

  /// 남은 entryId. 맨 앞이 현재 카드.
  final List<String> queue;

  /// 처음에 뽑은 카드(Retry에 씀).
  final List<String> entryIds;
  final Set<String> done;

  /// entryId → 이 회차의 첫 채점 결과(별 계산용).
  final Map<String, Rating> firstPass;
  final List<_Snapshot> _history;

  String? get current => queue.isEmpty ? null : queue.first;
  bool get isFinished => queue.isEmpty;
  bool get canUndo => _history.isNotEmpty;
  int get firstGood => firstPass.values.where((r) => r == Rating.good).length;

  /// good: 맨 앞을 빼고 done에 넣는다.
  /// again: 맨 앞을 빼고, 남은 개수 n일 때 min(n, 3 + nextInt(3)) 자리에 다시 넣는다(FR-SRS-03).
  /// [nextInt]는 RandomSource.nextInt를 넘긴다(domain은 포트를 모른다).
  Round grade(Rating rating, int Function(int max) nextInt) {
    final head = current;
    if (head == null) throw StateError('끝난 회차는 채점할 수 없다');
    final rest = queue.sublist(1);
    final List<String> nextQueue;
    var nextDone = done;
    if (rating == Rating.good) {
      nextQueue = rest;
      nextDone = {...done, head};
    } else {
      final pos = rest.isEmpty ? 0 : _min(rest.length, 3 + nextInt(3));
      nextQueue = [...rest]..insert(pos, head);
    }
    final snap = _Snapshot(queue, done, firstPass);
    final history = [..._history, snap];
    return Round._(
      id: id,
      no: no,
      stopId: stopId,
      queue: List.unmodifiable(nextQueue),
      entryIds: entryIds,
      done: Set.unmodifiable(nextDone),
      firstPass: firstPass.containsKey(head) ? firstPass : Map.unmodifiable({...firstPass, head: rating}),
      history: List.unmodifiable(history.length > maxUndo ? history.sublist(history.length - maxUndo) : history),
    );
  }

  Round undo() {
    if (_history.isEmpty) throw StateError('되돌릴 채점이 없다');
    final s = _history.last;
    return Round._(
      id: id,
      no: no,
      stopId: stopId,
      queue: s.queue,
      entryIds: entryIds,
      done: s.done,
      firstPass: s.firstPass,
      history: List.unmodifiable(_history.sublist(0, _history.length - 1)),
    );
  }

  static int _min(int a, int b) => a < b ? a : b;
}
