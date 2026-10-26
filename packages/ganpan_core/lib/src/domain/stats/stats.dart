/// 닫힌 회차 하나(통계용). [completed] = 10장을 끝까지 마침(KPI '학습 완료', PRD 1.5).
final class RoundRecord {
  const RoundRecord({required this.id, required this.no, required this.completed});

  final String id;
  final int no;
  final bool completed;

  @override
  bool operator ==(Object other) => other is RoundRecord && other.id == id && other.no == no && other.completed == completed;

  @override
  int get hashCode => Object.hash(id, no, completed);
}

/// 기기 안 통계 카운터 이름(KPI '거리 → 앱 연결').
abstract final class StatCounters {
  /// 카메라에서 학습 간판 상세 시트를 연 횟수.
  static const cameraDetailOpened = 'camera_detail_opened';

  /// 카메라에서 덱에 추가한 횟수(사진만 추가 포함).
  static const cameraAdded = 'camera_added';
}
