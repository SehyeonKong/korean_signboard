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

/// 안정 뒤 다수결 글자가 바뀌었다. 안정 전 변화는 내지 않는다(아직 보여준 게 없다).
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

  Quad get quad => _quad;
  Duration get lastSeen => _lastSeen;
  bool get stable => _stable;

  /// 최근 [StableLineTracker.voteWindow]프레임 다수결 글자.
  String get text => _text;
}

/// 줄 단위 추적(PRD FR-CAM-03·04, 설계서 3.5). 순수: 시간은 [FrameResult.timestamp]로만 받는다.
final class StableLineTracker {
  StableLineTracker({
    this.stableFor = const Duration(milliseconds: 400),
    this.iouThreshold = 0.5,
    this.lostAfter = const Duration(milliseconds: 1000),
    this.voteWindow = 5,
  });

  final Duration stableFor;
  final double iouThreshold;
  final Duration lostAfter;
  final int voteWindow;

  final _tracks = <TrackedLine>[];
  int _nextId = 1;

  List<TrackedLine> get tracks => List.unmodifiable(_tracks);

  List<TrackEvent> update(FrameResult frame) {
    final now = frame.timestamp;
    final events = <TrackEvent>[];

    // 1. 줄과 트랙 짝짓기: 조건(IoU·글자)을 만족하는 쌍을 IoU가 큰 순으로 하나씩.
    final pairs = <(double, int, TrackedLine)>[];
    for (final (i, l) in frame.lines.indexed) {
      for (final t in _tracks) {
        final o = iou(l.box, t.quad.bounds);
        if (o >= iouThreshold && _sameText(l.text, t)) pairs.add((o, i, t));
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
        _vote(n, l.text);
        _tracks.add(n);
        events.add(TrackStarted(n.id, l.quad, n.text));
        continue;
      }
      t
        .._quad = l.quad
        .._lastSeen = now;
      events.add(TrackMoved(t.id, l.quad));
      final before = t.text;
      _vote(t, l.text);
      if (t.stable && t.text != before) events.add(TextChanged(t.id, t.text));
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

  /// 정규화 글자가 같거나 자모 편집거리 1 이내. 트랙의 다수결 글자나 최근 글자 어느 쪽과든.
  bool _sameText(String raw, TrackedLine t) {
    final a = Normalizer.brandKey(raw);
    for (final s in {t.text, t._votes.last}) {
      final b = Normalizer.brandKey(s);
      if (a == b || Jamo.withinOne(Jamo.decompose(a), Jamo.decompose(b))) return true;
    }
    return false;
  }

  /// 최근 [voteWindow]개 다수결. 동률이면 가장 최근에 읽은 글자.
  void _vote(TrackedLine t, String text) {
    t._votes.add(text);
    if (t._votes.length > voteWindow) t._votes.removeAt(0);
    final counts = <String, int>{};
    for (final v in t._votes) {
      counts[v] = (counts[v] ?? 0) + 1;
    }
    final best = counts.values.reduce(math.max);
    t._text = t._votes.lastWhere((v) => counts[v] == best);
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
