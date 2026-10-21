import 'package:flutter/foundation.dart';
import 'package:ganpan_core/ganpan_core.dart';

import 'camera_feed.dart';

/// 카메라 화면 단계(설계서 7.4). paused·idle은 D38에서 더한다.
enum CameraPhase {
  /// 탭이 안 보이거나 앱이 백그라운드: 카메라를 닫아 둔 상태.
  off,
  checking,
  permissionNeeded,
  requesting,
  initializing,
  running,
  error,
}

/// 권한 확인 → 카메라 열기 → 글자 인식 → 닫기를 맡는 상태 기계. 화면이 보일 때 [activate], 가려지면 [deactivate].
/// 켜고 끄기가 겹치면 세대 번호로 늦게 끝난 쪽 결과를 버린다.
class CameraSession extends ChangeNotifier {
  CameraSession({
    required CameraPermission permission,
    required CameraFeedFactory feeds,
    required SignTextRecognizer<Object> Function() recognizers,
    required ResolveSignText resolve,
  })  : _permission = permission,
        _feeds = feeds,
        _recognizers = recognizers,
        _resolve = resolve;

  final CameraPermission _permission;
  final CameraFeedFactory _feeds;
  final SignTextRecognizer<Object> Function() _recognizers;
  final ResolveSignText _resolve;

  /// 마지막 인식 결과(카메라를 켤 때마다 비운다).
  final lastResult = ValueNotifier<FrameResult?>(null);

  /// 지금 추적 중인 줄(프레임마다 갱신).
  final tracks = ValueNotifier<List<TrackedLine>>(const []);

  /// 안정된 트랙의 사전 풀이(트랙 id → 풀이, 사전에 없으면 null). 안정 전 트랙은 키가 없다.
  final resolutions = ValueNotifier<Map<int, Resolution?>>(const {});

  CameraPhase _phase = CameraPhase.off;
  CameraPermissionStatus? _status;
  bool _deniedThisRun = false;
  CameraFeed? _feed;
  RecognizeFrames<Object>? _loop;
  int _gen = 0;
  bool _disposed = false;

  CameraPhase get phase => _phase;

  /// 마지막으로 확인한 권한 상태. 아직 확인 전이면 null.
  CameraPermissionStatus? get permissionStatus => _status;

  /// [CameraPhase.running]일 때만 있다.
  CameraFeed? get feed => _phase == CameraPhase.running ? _feed : null;

  /// 이번 실행에서 권한 창을 띄워 거부됐는지. Android는 한 번도 안 물은 상태도 denied라 따로 기억한다.
  bool get deniedThisRun => _deniedThisRun;

  /// 화면이 보이게 됐다. 이미 켜져 있으면 그대로, 권한 화면이면 설정에서 돌아온 경우를 위해 다시 확인한다.
  Future<void> activate() async {
    switch (_phase) {
      case CameraPhase.off || CameraPhase.permissionNeeded:
        break;
      case CameraPhase.checking ||
            CameraPhase.requesting ||
            CameraPhase.initializing ||
            CameraPhase.running ||
            CameraPhase.error:
        return;
    }
    final gen = ++_gen;
    if (_phase == CameraPhase.off) _set(CameraPhase.checking);
    final s = await _permission.status();
    if (gen != _gen) return;
    _status = s;
    if (s == CameraPermissionStatus.granted) {
      await _open(gen);
    } else {
      _set(CameraPhase.permissionNeeded);
    }
  }

  /// 화면이 가려졌다(다른 탭, 백그라운드). 카메라를 닫는다. 권한 창이 떠 있는 동안은 무시한다.
  Future<void> deactivate() async {
    if (_phase == CameraPhase.off || _phase == CameraPhase.requesting) return;
    if (_phase == CameraPhase.permissionNeeded) return;
    _gen++;
    _set(CameraPhase.off);
    await _shutdown();
  }

  /// 설명 화면의 "Allow camera".
  Future<void> requestPermission() async {
    if (_phase != CameraPhase.permissionNeeded) return;
    final gen = ++_gen;
    _set(CameraPhase.requesting);
    final s = await _permission.request();
    if (gen != _gen) return;
    _status = s;
    if (s == CameraPermissionStatus.granted) {
      await _open(gen);
    } else {
      _deniedThisRun = true;
      _set(CameraPhase.permissionNeeded);
    }
  }

  Future<bool> openSettings() => _permission.openSettings();

  /// 오류 화면의 "Retry".
  Future<void> retry() async {
    if (_phase != CameraPhase.error) return;
    _set(CameraPhase.off);
    await activate();
  }

  Future<void> _open(int gen) async {
    _set(CameraPhase.initializing);
    final feed = _feeds();
    try {
      await feed.open();
    } catch (e, st) {
      debugPrint('camera open failed: $e\n$st');
      await _closeQuietly(feed);
      if (gen == _gen) _set(CameraPhase.error);
      return;
    }
    if (gen != _gen) {
      // 여는 동안 탭을 떠났다.
      await _closeQuietly(feed);
      return;
    }
    _feed = feed;
    _startRecognition(feed, gen);
    _set(CameraPhase.running);
  }

  void _startRecognition(CameraFeed feed, int gen) {
    lastResult.value = null;
    tracks.value = const [];
    resolutions.value = const {};
    final clock = Stopwatch()..start();
    final tracker = StableLineTracker();
    final loop = RecognizeFrames<Object>(feed.frames, _recognizers(), elapsed: () => clock.elapsed);
    loop.results.listen((r) {
      lastResult.value = r;
      final events = tracker.update(r);
      tracks.value = tracker.tracks;
      if (kDebugMode) _logTrackEvents(events, r.timestamp);
      _onTrackEvents(events, gen);
      if (kDebugMode && loop.stats.processed % 20 == 0) {
        final st = loop.stats;
        debugPrint('[ocr] stats processed=${st.processed} dropped=${st.dropped} last=${st.lastOcr.inMilliseconds}ms '
            '(${(st.processed / clock.elapsed.inMilliseconds * 1000).toStringAsFixed(1)}/s)');
      }
    });
    // 연속 10회 실패하면 error(설계서 8장).
    loop.failures.listen((_) async {
      if (gen != _gen) return;
      _gen++;
      _set(CameraPhase.error);
      await _shutdown();
    });
    _loop = loop..start();
  }

  /// 안정·글자 바뀜 → 사전 풀이(FR-CAM-04). 잃은 트랙은 풀이도 지운다.
  void _onTrackEvents(List<TrackEvent> events, int gen) {
    for (final e in events) {
      switch (e) {
        case StableReached(:final trackId, :final text) || TextChanged(:final trackId, :final text):
          _resolve(text).then((r) {
            if (gen != _gen || _disposed) return;
            if (!tracks.value.any((t) => t.id == trackId)) return;
            resolutions.value = {...resolutions.value, trackId: r};
            if (kDebugMode) debugPrint('[resolve] #$trackId "$text" → ${r == null ? '-' : '${r.entry.id} (${r.match.kind.name})'}');
          });
        case TrackLost(:final trackId):
          if (resolutions.value.containsKey(trackId)) {
            resolutions.value = {...resolutions.value}..remove(trackId);
          }
        case TrackStarted() || TrackMoved():
          break;
      }
    }
  }

  static void _logTrackEvents(List<TrackEvent> events, Duration at) {
    for (final e in events) {
      final msg = switch (e) {
        StableReached(:final text) => 'stable "$text"',
        TextChanged(:final text) => 'changed "$text"',
        TrackLost() => 'lost',
        TrackStarted() || TrackMoved() => null,
      };
      if (msg != null) debugPrint('[track] ${at.inMilliseconds}ms #${e.trackId} $msg');
    }
  }

  /// 인식을 멈추고(진행 중인 OCR이 끝난 뒤 인식기 닫기) 카메라를 닫는다.
  Future<void> _shutdown() async {
    final loop = _loop, feed = _feed;
    _loop = null;
    _feed = null;
    try {
      await loop?.stop();
    } catch (_) {}
    if (feed != null) await _closeQuietly(feed);
  }

  Future<void> _closeQuietly(CameraFeed feed) async {
    try {
      await feed.close();
    } catch (_) {}
  }

  void _set(CameraPhase p) {
    if (_disposed) return;
    _phase = p;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _gen++;
    _shutdown();
    lastResult.dispose();
    tracks.dispose();
    resolutions.dispose();
    super.dispose();
  }
}
