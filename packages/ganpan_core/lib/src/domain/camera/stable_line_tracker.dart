import 'dart:math' as math;

import '../dictionary/image_asset.dart';
import '../matching/jamo.dart';
import '../matching/normalizer.dart';
import 'recognized_line.dart';

/// 추적 이벤트(설계서 3.5).
sealed class TrackEvent {
  const TrackEvent(this.trackId);

  final int trackId;
}

final class TrackStarted extends TrackEvent {
  const TrackStarted(super.trackId, this.quad, this.text);

  final Quad quad;
  final String text;
}

final class TrackMoved extends TrackEvent {
  const TrackMoved(super.trackId, this.quad);

  final Quad quad;
}

/// 트랙마다 한 번. 이때 [text](다수결)로 풀이·번역을 부른다(FR-CAM-04).
final class StableReached extends TrackEvent {
  const StableReached(super.trackId, this.text);

  final String text;
}

/// 안정 뒤 글자가 바뀌었다: 다른 글자가 [StableLineTracker.holdFor] 동안 계속 다수결이었을 때만.
/// 안정 전 변화는 내지 않는다(아직 보여준 게 없다).
final class TextChanged extends TrackEvent {
  const TextChanged(super.trackId, this.text);

  final String text;
}

final class TrackLost extends TrackEvent {
  const TrackLost(super.trackId);
}

/// 지금 추적 중인 줄(읽기 전용 보기).
final class TrackedLine {
  TrackedLine._(this.id, this.firstSeen, this._quad, this._lastSeen);

  final int id;
  final Duration firstSeen;
  Quad _quad;
  Duration _lastSeen;
  bool _stable = false;
  final List<String> _votes = [];
  String _text = '';

  /// 안정 뒤 보여준 글자와 다른 다수결 글자와 그 글자가 처음 다수결이 된 때(글자 바꾸기 대기).
  String? _pending;
  Duration? _pendingSince;

  Quad get quad => _quad;
  Duration get lastSeen => _lastSeen;
  bool get stable => _stable;

  /// 최근 [StableLineTracker.voteWindow]프레임 다수결 글자. 안정 뒤에는 보여준 글자(바꾸기는 [TextChanged]로).
  String get text => _text;

  /// 최근 창에서 [text]를 읽은 횟수(띄어쓰기만 다른 읽기 포함). 한두 번만 그렇게 읽힌 줄(잘못 읽기)은 낮다.
  int get support => _votes.where((v) => voteKey(v) == voteKey(_text)).length;

  /// 다수결에서 같은 글자로 보는 기준: 띄어쓰기만 다른 읽기('일점 042.933. 9995' · '일점042.933.9995')는 같다.
  static String voteKey(String s) => s.replaceAll(_space, '');
  static final _space = RegExp(r'\s');
}

/// 줄 단위 추적(PRD FR-CAM-03·04, 설계서 3.5). 순수: 시간은 [FrameResult.timestamp]로만 받는다.
final class StableLineTracker {
  StableLineTracker({
    this.stableFor = const Duration(milliseconds: 400),
    this.iouThreshold = 0.5,
    this.lostAfter = const Duration(milliseconds: 1000),
    this.voteWindow = 5,
    this.maxShift = 1.0,
    this.maxSizeRatio = 1.5,
    this.holdFor = const Duration(milliseconds: 800),
    this.sameSpotIou = 0.7,
    this.sameSpotWithin = const Duration(milliseconds: 1000),
  });

  final Duration stableFor;
  final double iouThreshold;
  final Duration lostAfter;
  final int voteWindow;

  /// 겹침이 [iouThreshold]에 못 미쳐도, 글자가 같고 중심 이동이 트랙 상자 긴 변 × [maxShift] 이내이며
  /// 가로·세로 크기 비가 [maxSizeRatio] 이내면 같은 줄로 본다(픽셀 기준). OCR 간격(0.2~0.5초) 동안
  /// 폰을 돌리면 상자가 크게 옮겨 가기 때문이다(노트8 실측, 사용자 결정 2026-10-22). 0이면 끈다.
  final double maxShift;
  final double maxSizeRatio;

  /// 안정된 줄의 글자는 다른 글자가 이만큼 계속 다수결이어야 바꾼다. 가만히 들고 있어도 OCR이 글자를
  /// 번갈아 읽어 판이 계속 바뀌던 문제(노트8, 사용자 보고 2026-10-27).
  final Duration holdFor;

  /// 글자가 (한 자모 넘게) 달라도 이만큼 겹치면 같은 줄의 다른 읽기로 보고 다수결에 넣는다(같은 자리에 판 두 장 방지).
  final double sameSpotIou;

  /// [sameSpotIou] 규칙은 이 안에 본 줄에만 쓴다. 더 오래 안 보인 자리에 다른 글자가 보이면 새로 비춘 간판이다.
  final Duration sameSpotWithin;

  final _tracks = <TrackedLine>[];
  int _nextId = 1;

  List<TrackedLine> get tracks => List.unmodifiable(_tracks);

  List<TrackEvent> update(FrameResult frame) {
    final now = frame.timestamp;
    final events = <TrackEvent>[];

    // 1. 줄과 트랙 짝짓기: 글자가 같은 쌍 중 겹침으로 맞는 쌍(점수 1+IoU)을 먼저, 그다음 거리로 맞는 쌍
    //    (점수 1 − 이동/한도)을 점수 순으로 하나씩.
    final pairs = <(double, int, TrackedLine)>[];
    for (final (i, l) in frame.lines.indexed) {
      for (final t in _tracks) {
        final prev = t.quad.bounds;
        if (!_sameText(l.text, t)) {
          final o = iou(l.box, prev);
          if (o >= sameSpotIou && now - t.lastSeen < sameSpotWithin) pairs.add((o, i, t));
          continue;
        }
        final o = iou(l.box, prev);
        if (o >= iouThreshold) {
          pairs.add((1 + o, i, t));
        } else if (_shiftScore(l.box, prev, frame.imageSize) case final d?) {
          pairs.add((d, i, t));
        }
      }
    }
    pairs.sort((a, b) => b.$1.compareTo(a.$1));
    final matched = <int, TrackedLine>{};
    final taken = <TrackedLine>{};
    for (final (_, i, t) in pairs) {
      if (matched.containsKey(i) || taken.contains(t)) continue;
      matched[i] = t;
      taken.add(t);
    }

    for (final (i, l) in frame.lines.indexed) {
      final t = matched[i];
      if (t == null) {
        final n = TrackedLine._(_nextId++, now, l.quad, now);
        _vote(n, l.text, now);
        _tracks.add(n);
        events.add(TrackStarted(n.id, l.quad, n.text));
        continue;
      }
      t
        .._quad = l.quad
        .._lastSeen = now;
      events.add(TrackMoved(t.id, l.quad));
      if (_vote(t, l.text, now)) events.add(TextChanged(t.id, t.text));
    }

    // 2. 안정 판정(트랙마다 한 번).
    for (final t in _tracks) {
      if (!t._stable && taken.contains(t) && now - t.firstSeen >= stableFor) {
        t._stable = true;
        events.add(StableReached(t.id, t.text));
      }
    }

    // 3. 오래 안 보인 트랙 정리.
    _tracks.removeWhere((t) {
      if (now - t.lastSeen < lostAfter) return false;
      events.add(TrackLost(t.id));
      return true;
    });
    return events;
  }

  void reset() => _tracks.clear();

  /// 안정 전 트랙을 모두 바로 안정으로 만든다(일시정지 프레임은 기다리지 않고 다 덮는다, FR-CAM-07).
  List<StableReached> stabilizeAll() => [
        for (final t in _tracks)
          if (!t._stable) StableReached(t.id, t.text),
      ]..forEach((e) => _tracks.firstWhere((t) => t.id == e.trackId)._stable = true);

  /// 거리로 맞으면 0~1 점수(가까울수록 큼), 아니면 null.
  double? _shiftScore(NormRect now, NormRect prev, ImageSize img) {
    if (maxShift <= 0) return null;
    final (w0, h0) = (prev.w * img.width, prev.h * img.height);
    final (w1, h1) = (now.w * img.width, now.h * img.height);
    if (w0 <= 0 || h0 <= 0 || w1 <= 0 || h1 <= 0) return null;
    bool near(double a, double b) => a / b <= maxSizeRatio && b / a <= maxSizeRatio;
    if (!near(w0, w1) || !near(h0, h1)) return null;
    final dx = (now.x + now.w / 2 - prev.x - prev.w / 2) * img.width;
    final dy = (now.y + now.h / 2 - prev.y - prev.h / 2) * img.height;
    final limit = math.max(w0, h0) * maxShift;
    final dist = math.sqrt(dx * dx + dy * dy);
    return dist <= limit ? 1 - dist / limit : null;
  }

  /// 정규화 글자가 같거나 자모 편집거리 1 이내. 트랙의 다수결 글자나 최근 글자 어느 쪽과든.
  bool _sameText(String raw, TrackedLine t) {
    final a = Normalizer.brandKey(raw);
    for (final s in {t.text, t._votes.last}) {
      final b = Normalizer.brandKey(s);
      if (a == b || Jamo.withinOne(Jamo.decompose(a), Jamo.decompose(b))) return true;
    }
    return false;
  }

  /// 최근 [voteWindow]개 다수결(띄어쓰기는 무시). 동률이면 가장 최근에 읽은 글자. 안정 전에는 바로 따르고,
  /// 안정 뒤에는 다른 글자가 [holdFor] 동안 계속 다수결일 때만 바꾼다. 바꿨으면 true.
  bool _vote(TrackedLine t, String text, Duration now) {
    t._votes.add(text);
    if (t._votes.length > voteWindow) t._votes.removeAt(0);
    final counts = <String, int>{};
    for (final v in t._votes) {
      final k = TrackedLine.voteKey(v);
      counts[k] = (counts[k] ?? 0) + 1;
    }
    final best = counts.values.reduce(math.max);
    final voted = t._votes.lastWhere((v) => counts[TrackedLine.voteKey(v)] == best);
    if (!t._stable) {
      t._text = voted;
      return false;
    }
    if (TrackedLine.voteKey(voted) == TrackedLine.voteKey(t._text)) {
      t._pending = t._pendingSince = null;
      return false;
    }
    if (voted != t._pending) {
      t._pending = voted;
      t._pendingSince = now;
    }
    if (now - t._pendingSince! < holdFor) return false;
    t
      .._text = voted
      .._pending = null
      .._pendingSince = null;
    return true;
  }
}

/// 두 상자의 IoU(겹친 넓이 / 합친 넓이).
double iou(NormRect a, NormRect b) {
  final w = math.min(a.right, b.right) - math.max(a.x, b.x);
  final h = math.min(a.bottom, b.bottom) - math.max(a.y, b.y);
  if (w <= 0 || h <= 0) return 0;
  final inter = w * h;
  return inter / (a.w * a.h + b.w * b.h - inter);
}
