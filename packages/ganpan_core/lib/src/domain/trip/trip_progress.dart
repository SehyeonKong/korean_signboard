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
