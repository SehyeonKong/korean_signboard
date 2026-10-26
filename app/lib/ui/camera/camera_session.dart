import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../common/perf_log.dart';
import 'camera_feed.dart';
import 'camera_overlay_model.dart';

/// 카메라 화면 단계(설계서 7.4). paused·idle은 D38에서 더한다.
enum CameraPhase {
  /// 탭이 안 보이거나 앱이 백그라운드: 카메라를 닫아 둔 상태.
  off,
  checking,
  permissionNeeded,
  requesting,
  initializing,
  running,

  /// 2분 동안 조작이 없어 카메라를 닫아 둔 상태. 탭하면 다시 켠다(FR-CAM-08).
  idle,
  error,
}

/// 권한 확인 → 카메라 열기 → 글자 인식(판 상태는 [CameraOverlayModel]) → 닫기를 맡는 상태 기계. 화면이 보일 때 [activate], 가려지면 [deactivate].
/// 켜고 끄기가 겹치면 세대 번호로 늦게 끝난 쪽 결과를 버린다.
class CameraSession extends ChangeNotifier {
  CameraSession({
    required CameraPermission permission,
    required CameraFeedFactory feeds,
    required SignTextRecognizer<Object> Function() recognizers,
    required ResolveSignText resolve,
    required TextTranslator translator,
    required TranslateLine translate,
    required EnsureTranslationModel ensureModel,
    this.lang = 'en',
  })  : _permission = permission,
        _feeds = feeds,
        _recognizers = recognizers,
        _resolve = resolve,
        _translator = translator,
        _translate = translate,
        _ensureModel = ensureModel;

  final CameraPermission _permission;
  final CameraFeedFactory _feeds;
  final SignTextRecognizer<Object> Function() _recognizers;
  final ResolveSignText _resolve;
  final TextTranslator _translator;
  final TranslateLine _translate;
  final EnsureTranslationModel _ensureModel;

  /// 번역 대상 언어('en', 'zh'). 다음에 켤 때부터 쓴다.
  String lang;

  /// 안정 시간(설정, FR-CAM-04). 다음에 카메라를 켤 때 적용.
  Duration stableFor = const Duration(milliseconds: 400);

  /// 켜져 있는 동안의 판 상태(꺼지면 null).
  final overlay = ValueNotifier<CameraOverlayModel?>(null);

  /// 지금 인식기가 사진을 잘라 줄 수 있으면(덱 추가·나중에 보기). 카메라가 꺼지면 null.
  SignPhotoCapture? photoCapture;

  /// 번역 모델 상태(켤 때 확인, 확인 전이면 null). 카메라 단계와 따로 둔다(설계서 7.4).
  final modelState = ValueNotifier<ModelState?>(null);

  /// 일시정지(프레임 고정, FR-CAM-07)와 손전등. 카메라를 닫으면 둘 다 꺼진다.
  final paused = ValueNotifier<bool>(false);
  final torch = ValueNotifier<bool>(false);

  /// 퀴즈 모드(FR-QUIZ-01). 카메라를 다시 켜도 유지한다.
  final quiz = ValueNotifier<bool>(false);

  void toggleQuiz() {
    quiz.value = !quiz.value;
    overlay.value?.quiz = quiz.value;
  }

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
      case CameraPhase.off || CameraPhase.permissionNeeded || CameraPhase.idle:
        break;
      case CameraPhase.checking ||
            CameraPhase.requesting ||
            CameraPhase.initializing ||
            CameraPhase.running ||
            CameraPhase.error:
        return;
    }
    final gen = ++_gen;
    if (_phase != CameraPhase.permissionNeeded) _set(CameraPhase.checking);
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
    if (_phase == CameraPhase.idle) return _set(CameraPhase.off);
    _gen++;
    _set(CameraPhase.off);
    await _shutdown();
  }

  /// 2분 무조작: 카메라를 닫고 '탭해서 재개' 화면(FR-CAM-08). 켜져 있을 때만.
  Future<void> goIdle() async {
    if (_phase != CameraPhase.running) return;
    _gen++;
    _set(CameraPhase.idle);
    await _shutdown();
  }

  /// 일시정지 토글(FR-CAM-07): 프리뷰와 인식을 멈추고, 지금 보이는 줄을 제한 없이 모두 덮는다.
  Future<void> togglePause() async {
    final feed = _feed, loop = _loop;
    if (_phase != CameraPhase.running || feed == null || loop == null) return;
    final next = !paused.value;
    paused.value = next;
    if (next) {
      loop.pause();
      overlay.value?.freeze();
      await feed.pausePreview();
    } else {
      await feed.resumePreview();
      loop.resume();
    }
  }

  Future<void> toggleTorch() async {
    final feed = _feed;
    if (_phase != CameraPhase.running || feed == null) return;
    final next = !torch.value;
    if (await feed.setTorch(next) && !_disposed) torch.value = next;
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
    unawaited(_checkModel(gen));
  }

  Future<void> _checkModel(int gen) async {
    final lang = this.lang;
    ModelState s;
    try {
      s = await _translator.modelState(lang);
    } catch (_) {
      s = ModelState.missing;
    }
    if (gen == _gen && !_disposed && modelState.value != ModelState.downloading) modelState.value = s;
  }

  /// 배너의 "Download"(FR-MT-02·03). 실패해도 카메라는 계속(배너만 남음).
  Future<void> downloadModel() async {
    if (modelState.value == ModelState.downloading) return;
    modelState.value = ModelState.downloading;
    final s = await _ensureModel(lang);
    if (_disposed) return;
    modelState.value = s;
    if (s == ModelState.ready) overlay.value?.onModelReady();
  }

  void _startRecognition(CameraFeed feed, int gen) {
    final recognizer = _recognizers();
    final model = CameraOverlayModel(
      resolve: _resolve,
      translate: _translate,
      lang: lang,
      modelReady: () => modelState.value == ModelState.ready,
      sampler: recognizer is PlateColorSampler ? recognizer as PlateColorSampler : null,
      stableFor: stableFor,
    );
    model.quiz = quiz.value;
    overlay.value = model;
    photoCapture = recognizer is SignPhotoCapture ? recognizer as SignPhotoCapture : null;
    final clock = Stopwatch()..start();
    final loop = RecognizeFrames<Object>(feed.frames, recognizer, elapsed: () => clock.elapsed);
    loop.results.listen((r) {
      model.onFrame(r);
      if (kPerfLog && loop.stats.processed % 20 == 0) {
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

  /// 인식을 멈추고(진행 중인 OCR이 끝난 뒤 인식기 닫기) 카메라를 닫는다.
  Future<void> _shutdown() async {
    final loop = _loop, feed = _feed, model = overlay.value;
    _loop = null;
    _feed = null;
    photoCapture = null;
    model?.close();
    if (!_disposed) {
      overlay.value = null;
      paused.value = false;
      torch.value = false;
    }
    try {
      await loop?.stop();
    } catch (_) {}
    if (feed != null) await _closeQuietly(feed);
    // 번역기는 화면에 있는 동안만(메모리 30~150MB, 설계서 6.9). 모델은 남는다.
    try {
      await _translator.close();
    } catch (_) {}
    model?.dispose();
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
    _shutdown().whenComplete(() {
      quiz.dispose();
      overlay.dispose();
      modelState.dispose();
      paused.dispose();
      torch.dispose();
    });
    super.dispose();
  }
}
