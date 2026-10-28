import 'package:flutter/foundation.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../common/perf_log.dart';

/// 카메라를 한 번 켠 동안의 판 상태(설계서 3.5·7.4): 줄 추적 → 사전 풀이 → 기계 번역 → 판 계획.
/// 프레임마다 [onFrame], 번역 모델이 준비되면 [onModelReady]. 끄면 [close]하고 버린다.
class CameraOverlayModel extends ChangeNotifier {
  CameraOverlayModel({
    required ResolveSignText resolve,
    required TranslateLine translate,
    required this.lang,
    required bool Function() modelReady,
    PlateColorSampler? sampler,
    Duration stableFor = const Duration(milliseconds: 400),
  })  : _tracker = StableLineTracker(
          stableFor: stableFor,
          // 노트8 OCR은 0.4초에 한 프레임이라 1초면 두세 번 놓쳐도 새 줄이 됐다(판이 다시 뜨며 글자가 바뀜).
          // 줄은 2.5초 기억하고, 판은 1초 넘게 안 보이면 숨긴다([visibleFor]). 사용자 보고 2026-10-27.
          lostAfter: const Duration(milliseconds: 2500),
          holdFor: const Duration(milliseconds: 1500),
        ),
        _resolve = resolve,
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

  final StableLineTracker _tracker;
  final _resolutions = <int, Resolution?>{};
  final _translations = <int, String>{};

  /// 지금 풀이·판이 가리키는 글자(줄의 글자가 바뀌어도 받아들이기 전까지는 이전 글자).
  final _raw = <int, String>{};

  /// 번역이 어느 글자의 번역인지. 글자가 바뀌면 새 번역이 올 때까지 이전 번역을 보여준다.
  final _translatedFrom = <int, String>{};

  /// 마지막 프레임 시각. 이만큼 넘게 안 보인 줄은 판을 숨긴다(줄은 더 오래 기억).
  Duration _now = Duration.zero;
  /// 노트8 OCR 간격(약 0.42초) 기준 세 프레임을 놓쳐도 판이 깜빡이지 않게 1.5초.
  static const visibleFor = Duration(milliseconds: 1500);

  /// 기계 번역 판은 같은 글자가 최근 창에서 이만큼 읽혀야 보여준다. 한두 번 잘못 읽힌 줄('한솥' → '한습')에
  /// 엉뚱한 번역('Hab')이 잠깐 뜨던 문제(사용자 보고 2026-10-27). 사전 판은 사전이 이미 확인이라 바로.
  static const machineSupport = 3;

  /// 한 번이라도 [machineSupport]번 읽히고 그 자리가 최근 [spotWindow]프레임 내내 같게 읽힌 줄
  /// (그 뒤 글자가 바뀌는 중에도 판을 숨기지 않는다).
  final _confirmed = <int>{};

  /// 줄 자리마다 최근 프레임에 그 자리를 가장 많이 덮은 줄의 글자(띄어쓰기 무시). 흐린 글씨는 같은 자리가
  /// 프레임마다 다르게 읽힌다('체중감량' → 제중·레감람·KO·캐중). 그런 자리에서 같은 글자가 세 번 나와도
  /// 잘못 읽기라 엉뚱한 번역('Removal')이 떴다(노트8, 2026-10-28).
  final _spot = <int, List<String>>{};
  static const spotWindow = 5;
  final _styles = <int, (PlateStyle, Duration)>{};

  /// 계측: 안정된 때부터 첫 판이 정해질 때까지(NFR-PERF-01 '안정→판 표시').
  final _stableClock = <int, Stopwatch>{};

  /// 동시에 번역기에 넣는 줄 수. 번역기는 직렬 큐라 화면의 줄을 다 넣으면 작은 줄·이미 사라진 줄이
  /// 중요한 줄 앞을 막는다(D37 노트8: 46줄 화면에서 안정→판 p90 1.7초). 화면에 남은 줄 중 크고 가운데에
  /// 가까운 줄부터 넣는다.
  static const maxInFlight = 2;
  final _inFlight = <int>{};

  /// 사전 풀이 중인 줄. 다 끝난 뒤에 번역 순서를 정한다(먼저 풀린 줄이 새치기하지 않게).
  final _resolving = <int>{};

  /// 이번 프레임에 번역이 null로 끝난 줄(한도·모델 없음·예외). 다음 프레임에 다시 시도한다.
  final _retryNextFrame = <int>{};
  bool _frozen = false;
  bool _closed = false;

  static final _noSample = PlateStyle.from(const []);

  /// 똑바로 세운 프레임 크기(첫 프레임 전에는 null).
  ImageSize? imageSize;
  List<TrackedLine> tracks = const [];

  /// 안정된 트랙의 사전 풀이(없으면 null). 안정 전 트랙은 키가 없다.
  Map<int, Resolution?> get resolutions => Map.unmodifiable(_resolutions);
  Map<int, String> get translations => Map.unmodifiable(_translations);

  /// 판이 가리키는 원문(시트·사진 자르기에 넘긴다).
  String rawFor(TrackedLine t) => _raw[t.id] ?? t.text;

  /// 판(번역·퀴즈)이 하나라도 있는지. 있으면 "Point at a sign" 안내를 숨긴다(QA L4).
  bool get hasPlate => tracks.any((t) => planFor(t) is! NoPlate);

  /// 기계 번역 판이 하나라도 있는지(출처 표기, AC-43).
  bool get hasMachinePlate =>
      tracks.any((t) => switch (planFor(t)) { TextPlate(source: PlateSource.machine) => true, _ => false });

  /// 판 색(아직 못 뽑았으면 반투명 검정).
  PlateStyle styleFor(int trackId) => _styles[trackId]?.$1 ?? _noSample;

  /// 퀴즈 모드(FR-QUIZ-01): 번역 판 대신 학습 간판에 "?"만.
  bool get quiz => _quiz;
  bool _quiz = false;
  set quiz(bool v) {
    if (v == _quiz) return;
    _quiz = v;
    notifyListeners();
  }

  /// 트랙 하나에 그릴 판(설계서 3.5 OverlayPlanner). 안정 전이거나 풀이 전이면 덮지 않는다.
  PlatePlan planFor(TrackedLine t) {
    if (!t.stable || !_resolutions.containsKey(t.id)) return const NoPlate();
    if (_now - t.lastSeen >= visibleFor) return const NoPlate();
    final plan = OverlayPlanner.plan(
      raw: rawFor(t),
      match: _resolutions[t.id]?.match,
      translation: _translations[t.id],
      quiz: _quiz,
      locale: lang,
    );
    if (plan is TextPlate && plan.source == PlateSource.machine && !_confirmed.contains(t.id) && !_frozen) {
      return const NoPlate();
    }
    return plan;
  }

  void onFrame(FrameResult r) {
    if (_closed) return;
    _translate.newFrame();
    _retryNextFrame.clear();
    _frozen = false;
    imageSize = r.imageSize;
    _now = r.timestamp;
    final events = _tracker.update(r);
    tracks = _tracker.tracks;
    _recordSpots(r.lines);
    for (final t in tracks) {
      if (t.stable && t.support >= machineSupport && _spotSteady(t)) _confirmed.add(t.id);
    }
    if (kPerfLog) _log(events, r.timestamp);
    for (final e in events) {
      switch (e) {
        case StableReached(:final trackId, :final text) || TextChanged(:final trackId, :final text):
          if (kPerfLog && e is StableReached) _stableClock[trackId] = Stopwatch()..start();
          _interpret(trackId, text);
        case TrackLost(:final trackId):
          _resolutions.remove(trackId);
          _translations.remove(trackId);
          _raw.remove(trackId);
          _translatedFrom.remove(trackId);
          _confirmed.remove(trackId);
          _spot.remove(trackId);
          _styles.remove(trackId);
          _stableClock.remove(trackId);
        case TrackStarted() || TrackMoved():
          break;
      }
    }
    _sampleColors(r.timestamp, {for (final e in events) if (e is TrackMoved) e.trackId});
    _pumpTranslations();
    notifyListeners();
  }

  /// 모델을 막 받았다: 이미 안정된 줄 중 번역이 필요한 줄을 번역한다.
  void onModelReady() => _pumpTranslations();

  void close() => _closed = true;

  /// 일시정지 프레임: 지금 보이는 줄을 기다리지 않고 모두 안정으로 보고, 번역 한도 없이 풀이·번역한다(FR-CAM-07).
  void freeze() {
    if (_closed) return;
    _frozen = true;
    for (final e in _tracker.stabilizeAll()) {
      _interpret(e.trackId, e.text);
    }
    tracks = _tracker.tracks;
    notifyListeners();
  }

  void _recordSpots(List<RecognizedLine> lines) {
    for (final t in tracks) {
      if (_confirmed.contains(t.id)) continue;
      RecognizedLine? best;
      var most = LinePicker.maxOverlap;
      for (final l in lines) {
        final o = LinePicker.overlapRatio(t.quad.bounds, l.box);
        if (o >= most) (best, most) = (l, o);
      }
      if (best == null) continue;
      final seen = _spot.putIfAbsent(t.id, () => []);
      seen.add(TrackedLine.voteKey(best.text));
      if (seen.length > spotWindow) seen.removeAt(0);
    }
  }

  bool _spotSteady(TrackedLine t) => _spot[t.id]?.every((s) => s == TrackedLine.voteKey(t.text)) ?? false;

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
  Future<void> _interpret(int id, String text) async {
    _resolving.add(id);
    final Resolution? r;
    try {
      r = await _resolve(text);
    } finally {
      _resolving.remove(id);
    }
    if (!_current(id, text)) return _pumpTranslations();
    // 사전에 맞은 줄을 사전에 없는(또는 일부만 맞는) 글자로 바꾸지 않는다: 가만히 있어도 OCR이 잘못 읽어
    // 한솥(Hansot) 판이 한슬·한솔로 바뀌던 문제(노트8, 사용자 보고 2026-10-27)
    if (_full(_resolutions[id]) && !_full(r)) {
      perfLog('[resolve] #$id "$text" 무시(사전 판 유지)');
      return;
    }
    _resolutions[id] = r;
    _raw[id] = text;
    perfLog('[resolve] #$id "$text" → ${r == null ? '-' : '${r.entry.id} (${r.match.kind.name})'}');
    _platedYet(id);
    notifyListeners();
    _pumpTranslations();
  }

  /// 번역이 필요한 안정 줄(사전에 없거나 부분 포함, 한글 있음, 덮을 만한 크기) 중 우선순위가 높은 줄부터
  /// [maxInFlight]개까지 번역기에 넣는다.
  void _pumpTranslations() {
    final image = imageSize;
    if (_closed || image == null || !_modelReady() || _inFlight.length >= maxInFlight) return;
    if (_resolving.isNotEmpty) return; // 마지막 풀이가 끝나면 다시 부른다
    final candidates = <(double, TrackedLine)>[];
    for (final t in tracks) {
      if (!t.stable || _inFlight.contains(t.id) || _retryNextFrame.contains(t.id)) continue;
      if (!_resolutions.containsKey(t.id) || _translatedFrom[t.id] == rawFor(t)) continue;
      if (_now - t.lastSeen >= visibleFor) continue; // 안 보이는 줄은 번역 순서에 넣지 않는다
      if (!_needsMt(_resolutions[t.id]) || !containsHangul(rawFor(t)) || _hasPhone(rawFor(t))) continue;
      final p = LinePicker.imagePriority(t.quad, image);
      if (p != null) candidates.add((p, t));
    }
    candidates.sort((a, b) => b.$1.compareTo(a.$1));
    for (final (_, t) in candidates.take(maxInFlight - _inFlight.length)) {
      _translateTrack(t.id, rawFor(t));
    }
  }

  Future<void> _translateTrack(int id, String text) async {
    _inFlight.add(id);
    final sw = Stopwatch()..start();
    final mt = await _translate(text, lang, force: _frozen);
    _inFlight.remove(id);
    if (_closed) return;
    if (mt == null) {
      _retryNextFrame.add(id);
    } else if (_current(id, text)) {
      _translations[id] = mt;
      _translatedFrom[id] = text;
      perfLog('[mt] #$id ${sw.elapsedMilliseconds}ms "$text" → "$mt"');
      _platedYet(id);
      notifyListeners();
    }
    _pumpTranslations();
  }

  void _platedYet(int id) {
    if (!kPerfLog) return;
    final clock = _stableClock[id];
    if (clock == null) return;
    final t = tracks.where((t) => t.id == id).firstOrNull;
    if (t == null) return;
    if (planFor(t) case TextPlate(:final source)) {
      _stableClock.remove(id);
      perfLog('[perf] plate #$id ${clock.elapsedMilliseconds}ms ${source.name}');
    }
  }

  /// 전화번호가 든 줄(지점명·주소·전화)은 기계 번역하지 않는다. 지명을 낱말로 옮겨 'Daejeon Daejeon Bronze,
  /// 042.933. 9995'처럼 엉뚱해지고, 배울 거리도 아니다(노트8, 2026-10-28).
  static bool _hasPhone(String s) => _phone.hasMatch(s);
  static final _phone = RegExp(r'\d{2,4}\s?[.\-)]\s?\d{3,4}\s?[.\-]\s?\d{4}');

  static bool _full(Resolution? r) => r != null && r.match.kind != MatchKind.partial;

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
