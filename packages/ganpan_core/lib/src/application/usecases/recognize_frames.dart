import 'dart:async';

import '../../domain/camera/frame_gate.dart';
import '../../domain/camera/recognized_line.dart';
import '../ports/sign_text_recognizer.dart';

/// 처리 통계(설계서 6.1 계측). 디버그 화면·로그용.
final class RecognitionStats {
  int processed = 0;
  int dropped = 0;
  int consecutiveFailures = 0;

  /// 마지막으로 처리한 프레임의 OCR 시간.
  Duration lastOcr = Duration.zero;
}

/// 카메라 프레임 → [FrameGate] → OCR → [results]. 프레임 하나가 실패하면 그 프레임만 버리고,
/// 연속 [maxFailures]회 실패하면 [failures]로 알린다(설계서 8장).
final class RecognizeFrames<F> {
  RecognizeFrames(
    this._frames,
    this._recognizer, {
    required Duration Function() elapsed,
    FrameGate? gate,
    this.maxFailures = 10,
  })  : _elapsed = elapsed,
        _gate = gate ?? FrameGate();

  final Stream<F> _frames;
  final SignTextRecognizer<F> _recognizer;
  final Duration Function() _elapsed;
  final FrameGate _gate;
  final int maxFailures;

  final stats = RecognitionStats();
  final _results = StreamController<FrameResult>.broadcast(sync: true);
  final _failures = StreamController<int>.broadcast(sync: true);
  StreamSubscription<F>? _sub;
  Future<void>? _inFlight;
  bool _stopped = false;
  bool _paused = false;

  /// 일시정지(FR-CAM-07): 프레임은 받되 처리하지 않는다.
  bool get paused => _paused;
  void pause() => _paused = true;
  void resume() => _paused = false;

  Stream<FrameResult> get results => _results.stream;

  /// 연속 실패 횟수가 [maxFailures]에 닿을 때마다 그 횟수를 낸다.
  Stream<int> get failures => _failures.stream;

  void start() {
    assert(_sub == null && !_stopped, '한 번만 시작한다');
    _sub = _frames.listen(_onFrame);
  }

  void _onFrame(F frame) {
    final now = _elapsed();
    if (_stopped || _paused || !_gate.tryEnter(now)) {
      stats.dropped++;
      return;
    }
    _inFlight = _process(frame, now);
  }

  Future<void> _process(F frame, Duration now) async {
    try {
      final result = await _recognizer.recognize(frame, now);
      if (_stopped) return;
      stats.processed++;
      stats.consecutiveFailures = 0;
      stats.lastOcr = _elapsed() - now;
      _results.add(result);
    } catch (_) {
      if (_stopped) return;
      stats.processed++;
      if (++stats.consecutiveFailures == maxFailures) _failures.add(stats.consecutiveFailures);
    } finally {
      _gate.exit();
    }
  }

  /// 프레임 구독을 끊고, 진행 중인 인식이 끝나길 기다린 뒤 인식기를 닫는다.
  Future<void> stop() async {
    if (_stopped) return;
    _stopped = true;
    await _sub?.cancel();
    await _inFlight;
    await _recognizer.close();
    // 브로드캐스트 close의 Future는 리스너가 없으면 끝나지 않을 수 있어 기다리지 않는다.
    unawaited(_results.close());
    unawaited(_failures.close());
  }
}
