import '../study/round_planner.dart';
import 'stop.dart';

/// 별 = 처음 채점의 Good 수(PRD FR-ROUTE-03): 전부 → 3, 80% 이상 → 2, 그 밖 → 1.
abstract final class StarRule {
  /// 10장이 안 되는 회차(좁은 학습 범위)도 10장 기준으로 센다: 1/1 → ★ (QA H1).
  static int of(int firstGood, int total) {
    final n = total < RoundPlanner.roundSize ? RoundPlanner.roundSize : total;
    if (firstGood >= n) return 3;
    if (firstGood >= (n * 0.8).ceil()) return 2;
    return 1;
  }
}

/// 노선도의 정거장 표시.
enum StopState { current, cleared, open, locked }

/// 정거장별 기록(PRD 7.3 stop_progress). 팩에서 빠진 정거장 기록도 지우지 않는다.
final class StopRecord {
  const StopRecord({required this.bestStars, this.clearedAt, required this.firstSeenAt, this.visitedAt});

  final int bestStars;
  final DateTime? clearedAt;

  /// NEW 표시용 처음 본 시각.
  final DateTime firstSeenAt;
  final DateTime? visitedAt;

  bool get cleared => bestStars > 0;

  StopRecord copyWith({int? bestStars, DateTime? clearedAt, DateTime? visitedAt}) => StopRecord(
        bestStars: bestStars ?? this.bestStars,
        clearedAt: clearedAt ?? this.clearedAt,
        firstSeenAt: firstSeenAt,
        visitedAt: visitedAt ?? this.visitedAt,
      );

  @override
  bool operator ==(Object other) =>
      other is StopRecord &&
      other.bestStars == bestStars &&
      other.clearedAt == clearedAt &&
      other.firstSeenAt == firstSeenAt &&
      other.visitedAt == visitedAt;

  @override
  int get hashCode => Object.hash(bestStars, clearedAt, firstSeenAt, visitedAt);

  @override
  String toString() => 'StopRecord(★$bestStars)';
}

/// 여행 노선 진행(설계서 3.10). 정거장 id 기준으로 저장한다.
final class TripProgress {
  const TripProgress({required this.currentStopId, required this.roundNo, this.completedAt, this.records = const {}});

  factory TripProgress.start(String firstStopId) => TripProgress(currentStopId: firstStopId, roundNo: 0);

  /// 여행 시작: 첫 정거장, 모든 정거장에 같은 시각의 빈 기록(이후 팩에 생긴 정거장만 NEW가 된다).
  factory TripProgress.begin(StopCatalog catalog, DateTime now) => TripProgress(
        currentStopId: catalog.isEmpty ? '' : catalog.ordered.first.id,
        roundNo: 0,
        records: Map.unmodifiable({
          for (final s in catalog.ordered) s.id: StopRecord(bestStars: 0, firstSeenAt: now),
        }),
      );

  final String currentStopId;

  /// 마지막으로 시작한 회차 번호.
  final int roundNo;

  /// 처음 완주한 시각.
  final DateTime? completedAt;
  final Map<String, StopRecord> records;

  bool get isComplete => completedAt != null;

  /// 회차 카드 고르기에서 '지나온' 정거장: 별이 있는 정거장과 현재 정거장.
  /// 지나온 구간에 새로 끼워진 정거장은 별이 없으니 아직 안 간 정거장으로 본다(FR-ROUTE-12).
  Set<String> get reachedStopIds => {
        for (final MapEntry(:key, :value) in records.entries) if (value.cleared) key,
        currentStopId,
      };

  /// 회차를 마쳤을 때(설계서 3.10): 최고 별만 저장, 정거장은 그대로.
  /// 카탈로그의 모든 정거장에 별이 생기면 처음 한 번 완주 시각을 남긴다.
  TripProgress finishRound({
    required String stopId,
    required int stars,
    required DateTime now,
    required StopCatalog catalog,
  }) {
    final old = records[stopId];
    final rec = old == null
        ? StopRecord(bestStars: stars, clearedAt: now, firstSeenAt: now, visitedAt: now)
        : StopRecord(
            bestStars: stars > old.bestStars ? stars : old.bestStars,
            clearedAt: old.clearedAt ?? now,
            firstSeenAt: old.firstSeenAt,
            visitedAt: now,
          );
    final next = {...records, stopId: rec};
    final allCleared = catalog.ordered.every((s) => (next[s.id]?.bestStars ?? 0) > 0);
    return TripProgress(
      currentStopId: currentStopId,
      roundNo: roundNo,
      completedAt: completedAt ?? (allCleared && !catalog.isEmpty ? now : null),
      records: Map.unmodifiable(next),
    );
  }

  bool _cleared(String id) => (records[id]?.bestStars ?? 0) > 0;

  /// 다음 정거장(FR-ROUTE-11): 현재보다 order가 큰 별 없는 첫 정거장 → 없으면 처음부터 → 없으면 null.
  /// 완주 후에는 null(사용자가 고른다).
  Stop? nextStop(StopCatalog catalog) {
    if (isComplete) return null;
    final here = catalog.byId(currentStopId);
    final from = here?.order ?? -1;
    for (final s in catalog.ordered) {
      if (s.order > from && !_cleared(s.id)) return s;
    }
    for (final s in catalog.ordered) {
      if (s.id != currentStopId && !_cleared(s.id)) return s;
    }
    return null;
  }

  /// Next flight: 다음 정거장이 있으면 그곳이 현재가 된다. 없으면 그대로.
  TripProgress nextFlight(StopCatalog catalog) {
    final next = nextStop(catalog);
    return next == null ? this : copyWith(currentStopId: next.id);
  }

  /// 카탈로그에 있는 정거장만 센다(빠진 정거장 기록은 보관만).
  int clearedCount(StopCatalog catalog) => catalog.ordered.where((s) => _cleared(s.id)).length;

  int starSum(StopCatalog catalog) =>
      catalog.ordered.fold(0, (n, s) => n + (records[s.id]?.bestStars ?? 0));

  /// NEW 배지(FR-ROUTE-12): 여행 시작 뒤 팩에 새로 생겼고 아직 들르지 않은 정거장.
  bool isNew(String stopId) {
    final rec = records[stopId];
    if (rec == null || rec.visitedAt != null || records.isEmpty) return false;
    final baseline = records.values.map((r) => r.firstSeenAt).reduce((a, b) => a.isBefore(b) ? a : b);
    return rec.firstSeenAt.isAfter(baseline);
  }

  /// 자유 여행 기본 목적지: 첫 NEW 정거장, 없으면 현재 정거장(FR-ROUTE-12).
  String freeTravelDefault(StopCatalog catalog) {
    for (final s in catalog.ordered) {
      if (isNew(s.id)) return s.id;
    }
    return currentStopId;
  }

  /// 별 받은 정거장을 다시 하는 중(완주 후 자유 여행 포함). 회차에 그 정거장의 본 카드도 넣는다.
  bool get revisiting => isComplete || _cleared(currentStopId);

  /// 노선 순서상 아직 별을 못 받은 맨 앞 정거장. 다시 하기 중이면 돌아갈 곳.
  String? frontier(StopCatalog catalog) => _cleared(currentStopId) ? nextStop(catalog)?.id : currentStopId;

  /// 고를 수 있는 정거장: 완주 후에는 전부, 완주 전에는 별 받은 곳과 [frontier].
  bool canChoose(String stopId, StopCatalog catalog) =>
      catalog.byId(stopId) != null && (isComplete || _cleared(stopId) || stopId == frontier(catalog));

  /// 노선도에서 정거장 고르기(FR-ROUTE-08). 안 간 정거장은 거부한다.
  TripProgress chooseStop(String stopId, StopCatalog catalog) {
    if (catalog.byId(stopId) == null) throw ArgumentError.value(stopId, 'stopId', '카탈로그에 없는 정거장');
    if (!canChoose(stopId, catalog)) throw StateError('아직 가지 않은 정거장');
    return copyWith(currentStopId: stopId);
  }

  /// 팩 교체 직후(설계서 3.10 ReconcileTrip): 새 정거장 기록(NEW), 현재 정거장이 빠졌으면
  /// 예전 order 기준 다음 정거장(없으면 첫 정거장)으로. 빠진 정거장 기록과 완주 상태는 그대로.
  ReconcileResult reconcile({required StopCatalog previous, required StopCatalog next, required DateTime now}) {
    final added = [for (final s in next.ordered) if (!records.containsKey(s.id)) s.id];
    final recs = {
      ...records,
      for (final id in added) id: StopRecord(bestStars: 0, firstSeenAt: now),
    };
    var current = currentStopId;
    var moved = false;
    if (next.byId(current) == null && !next.isEmpty) {
      final oldOrder = previous.byId(current)?.order;
      current = (oldOrder == null ? null : next.after(oldOrder))?.id ?? next.ordered.first.id;
      moved = true;
    }
    return ReconcileResult(
      trip: TripProgress(
        currentStopId: current,
        roundNo: roundNo,
        completedAt: completedAt,
        records: Map.unmodifiable(recs),
      ),
      newStops: added,
      movedCurrent: moved,
    );
  }

  /// [catalog]를 주면 다시 하기 중 돌아갈 정거장([frontier])도 open이다.
  StopState stateOf(String stopId, {StopCatalog? catalog}) {
    if (stopId == currentStopId) return StopState.current;
    if (_cleared(stopId)) return StopState.cleared;
    if (isComplete || (catalog != null && stopId == frontier(catalog))) return StopState.open;
    return StopState.locked;
  }

  TripProgress copyWith({
    String? currentStopId,
    int? roundNo,
    DateTime? completedAt,
    Map<String, StopRecord>? records,
  }) =>
      TripProgress(
        currentStopId: currentStopId ?? this.currentStopId,
        roundNo: roundNo ?? this.roundNo,
        completedAt: completedAt ?? this.completedAt,
        records: records ?? this.records,
      );

  @override
  bool operator ==(Object other) {
    if (other is! TripProgress ||
        other.currentStopId != currentStopId ||
        other.roundNo != roundNo ||
        other.completedAt != completedAt ||
        other.records.length != records.length) {
      return false;
    }
    for (final MapEntry(:key, :value) in records.entries) {
      if (other.records[key] != value) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(currentStopId, roundNo, completedAt, records.length);

  @override
  String toString() => 'TripProgress($currentStopId, round $roundNo, complete: $isComplete, $records)';
}

final class ReconcileResult {
  const ReconcileResult({required this.trip, required this.newStops, required this.movedCurrent});

  final TripProgress trip;

  /// 노선도 "N new stops added" 띠.
  final List<String> newStops;
  final bool movedCurrent;
}
