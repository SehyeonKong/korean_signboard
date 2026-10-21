/// 백프레셔(FR-CAM-02, 설계서 6.1): 처리 중에는 새 프레임을 버리고, 처리 시작 간격은 최소 [minInterval].
/// 시간은 호출하는 쪽이 넘긴다(카메라를 켠 뒤 지난 시간).
final class FrameGate {
  FrameGate({this.minInterval = const Duration(milliseconds: 150)});

  final Duration minInterval;
  bool _busy = false;
  Duration? _lastStart;

  bool get busy => _busy;

  /// 이 프레임을 처리해도 되면 true(처리 중으로 바뀐다). 끝나면 [exit].
  bool tryEnter(Duration now) {
    if (_busy) return false;
    final last = _lastStart;
    if (last != null && now - last < minInterval) return false;
    _busy = true;
    _lastStart = now;
    return true;
  }

  void exit() => _busy = false;

  void reset() {
    _busy = false;
    _lastStart = null;
  }
}
