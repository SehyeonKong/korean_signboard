import 'package:flutter/foundation.dart';
import 'package:ganpan_core/ganpan_core.dart';

/// 카메라를 한 번 켠 동안의 판 상태(설계서 3.5·7.4): 줄 추적 → 사전 풀이 → 기계 번역 → 판 계획.
/// 프레임마다 [onFrame], 번역 모델이 준비되면 [onModelReady]. 끄면 [close]하고 버린다.
class CameraOverlayModel extends ChangeNotifier {
  CameraOverlayModel({
    required ResolveSignText resolve,
    required TranslateLine translate,
    required this.lang,
    required bool Function() modelReady,
    PlateColorSampler? sampler,
  })  : _resolve = resolve,
        _translate = translate,
        _modelReady = modelReady,
        _sampler = sampler;

  final ResolveSignText _resolve;
  final TranslateLine _translate;
  final bool Function() _modelReady;
  final PlateColorSampler? _sampler;

  /// 판 색을 다시 뽑는 간격(설계서 6.10: 안정될 때와 이후 1초마다).
  static const resampleEvery = Duration(seconds: 1);

  /// 번역·label 언어('en', 'zh').
  final String lang;

  final _tracker = StableLineTracker();
  final _resolutions = <int, Resolution?>{};
  final _translations = <int, String>{};
  final _styles = <int, (PlateStyle, Duration)>{};
  bool _closed = false;

  static final _noSample = PlateStyle.from(const []);

  /// 똑바로 세운 프레임 크기(첫 프레임 전에는 null).
  ImageSize? imageSize;
  List<TrackedLine> tracks = const [];

  /// 안정된 트랙의 사전 풀이(없으면 null). 안정 전 트랙은 키가 없다.
  Map<int, Resolution?> get resolutions => Map.unmodifiable(_resolutions);
  Map<int, String> get translations => Map.unmodifiable(_translations);

  /// 기계 번역 판이 하나라도 있는지(출처 표기, AC-43).
  bool get hasMachinePlate =>
      tracks.any((t) => switch (planFor(t)) { TextPlate(source: PlateSource.machine) => true, _ => false });

  /// 판 색(아직 못 뽑았으면 반투명 검정).
  PlateStyle styleFor(int trackId) => _styles[trackId]?.$1 ?? _noSample;

  /// 트랙 하나에 그릴 판(설계서 3.5 OverlayPlanner). 안정 전이거나 풀이 전이면 덮지 않는다.
  PlatePlan planFor(TrackedLine t, {bool quiz = false}) {
    if (!t.stable || !_resolutions.containsKey(t.id)) return const NoPlate();
    return OverlayPlanner.plan(
      raw: t.text,
      match: _resolutions[t.id]?.match,
      translation: _translations[t.id],
      quiz: quiz,
      locale: lang,
    );
  }

  void onFrame(FrameResult r) {
    if (_closed) return;
    _translate.newFrame();
    imageSize = r.imageSize;
    final events = _tracker.update(r);
    tracks = _tracker.tracks;
    if (kDebugMode) _log(events, r.timestamp);
    for (final e in events) {
      switch (e) {
        case StableReached(:final trackId, :final text) || TextChanged(:final trackId, :final text):
          _translations.remove(trackId);
          _interpret(trackId, text);
        case TrackLost(:final trackId):
          _resolutions.remove(trackId);
          _translations.remove(trackId);
          _styles.remove(trackId);
        case TrackStarted() || TrackMoved():
          break;
      }
    }
    _sampleColors(r.timestamp, {for (final e in events) if (e is TrackMoved) e.trackId});
    notifyListeners();
  }

  /// 모델을 막 받았다: 이미 안정된 줄 중 번역이 필요한 줄을 번역한다.
  void onModelReady() {
    for (final t in tracks) {
      if (t.stable && _resolutions.containsKey(t.id) && _needsMt(_resolutions[t.id]) && containsHangul(t.text)) {
        _translateTrack(t.id, t.text);
      }
    }
  }

  void close() => _closed = true;

  /// 일시정지 프레임: 지금 보이는 줄을 기다리지 않고 모두 안정으로 보고, 번역 한도 없이 풀이·번역한다(FR-CAM-07).
  void freeze() {
    if (_closed) return;
    for (final e in _tracker.stabilizeAll()) {
      _interpret(e.trackId, e.text, force: true);
    }
    tracks = _tracker.tracks;
    notifyListeners();
  }

  /// 이번 프레임에 보인 안정 트랙 중 판 색이 없거나 1초 지난 것만 다시 뽑는다(프레임 = 인식기가 방금 처리한 것).
  void _sampleColors(Duration now, Set<int> seen) {
    final sampler = _sampler;
    if (sampler == null) return;
    for (final t in tracks) {
      if (!t.stable || !seen.contains(t.id)) continue;
      final prev = _styles[t.id];
      if (prev != null && now - prev.$2 < resampleEvery) continue;
      _styles[t.id] = (PlateStyle.from(sampler.ringsAt(t.quad)), now);
    }
  }

  /// 사전 풀이 → (사전에 없거나 부분 포함이면) 기계 번역. 그사이 글자가 바뀌었거나 줄을 잃었으면 버린다.
  Future<void> _interpret(int id, String text, {bool force = false}) async {
    final r = await _resolve(text);
    if (!_current(id, text)) return;
    _resolutions[id] = r;
    if (kDebugMode) debugPrint('[resolve] #$id "$text" → ${r == null ? '-' : '${r.entry.id} (${r.match.kind.name})'}');
    notifyListeners();
    if (_needsMt(r) && containsHangul(text)) await _translateTrack(id, text, force: force);
  }

  Future<void> _translateTrack(int id, String text, {bool force = false}) async {
    if (!_modelReady()) return;
    final mt = await _translate(text, lang, force: force);
    if (mt == null || !_current(id, text)) return;
    _translations[id] = mt;
    if (kDebugMode) debugPrint('[mt] #$id "$text" → "$mt"');
    notifyListeners();
  }

  static bool _needsMt(Resolution? r) => r == null || r.match.kind == MatchKind.partial;

  bool _current(int id, String text) => !_closed && tracks.any((t) => t.id == id && t.text == text);

  static void _log(List<TrackEvent> events, Duration at) {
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
}
