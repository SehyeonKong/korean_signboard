import 'dart:math' as math;

import '../dictionary/image_asset.dart';
import 'recognized_line.dart';
import 'view_mapping.dart';

/// 완성형 한글 음절이 하나라도 있는지(한글 없는 줄은 덮지도 번역하지도 않는다, FR-CAM-06).
bool containsHangul(String s) => s.runes.any((r) => r >= 0xAC00 && r <= 0xD7A3);

/// 덮을 줄 후보(트랙 하나).
final class PickCandidate {
  const PickCandidate(this.id, this.text, this.quad, {this.matched = false});

  final int id;
  final String text;
  final Quad quad;

  /// 사전에 맞았는지.
  final bool matched;
}

/// 덮을 줄 고르기(PRD FR-CAM-06, 설계서 3.5).
abstract final class LinePicker {
  /// 글자 높이 하한(화면 높이 대비).
  static const minTextHeight = 0.025;

  /// 사전에 맞은 줄을 먼저, 그다음 점수(넓이 × 화면 중앙과의 가까움) 순으로 최대 [maxLines]개.
  /// 앞서 고른 줄과 [maxOverlap] 이상 겹치는 줄은 뺀다.
  /// [maxLines]가 null이면 제한 없음(일시정지 프레임).
  /// [keep]: 지난 프레임에 판을 보여주던 줄. 사전에 맞았는지가 같으면 점수보다 먼저 고른다(겹친 두 줄의 점수가
  /// 프레임마다 엎치락뒤치락해 판이 번갈아 바뀌지 않게, 사용자 보고 2026-10-27).
  static List<PickCandidate> pick(List<PickCandidate> lines, ViewMapping view,
      {int? maxLines = 10, Set<int> keep = const {}}) {
    final scored = <(PickCandidate, double)>[];
    for (final c in lines) {
      if (!containsHangul(c.text) || !view.isVisible(c.quad.bounds)) continue;
      final pts = view.mapQuad(c.quad);
      if (_textHeight(pts) < view.viewHeight * minTextHeight) continue;
      scored.add((c, _score(pts, view)));
    }
    scored.sort((a, b) {
      if (a.$1.matched != b.$1.matched) return a.$1.matched ? -1 : 1;
      final ka = keep.contains(a.$1.id), kb = keep.contains(b.$1.id);
      if (ka != kb) return ka ? -1 : 1;
      return b.$2.compareTo(a.$2);
    });
    // 이미 고른 줄과 많이 겹치면 뺀다(같은 간판을 OCR이 전체·일부 두 줄로 읽으면 판이 겹쳐 그려짐, 노트8 '한솥')
    final picked = <PickCandidate>[];
    for (final (c, _) in scored) {
      if (maxLines != null && picked.length >= maxLines) break;
      if (picked.any((p) => overlapRatio(p.quad.bounds, c.quad.bounds) >= maxOverlap)) continue;
      picked.add(c);
    }
    return picked;
  }

  /// 이만큼(작은 쪽 넓이 대비) 겹치면 같은 자리로 본다.
  static const maxOverlap = 0.5;

  /// 겹친 넓이 ÷ 둘 중 작은 상자 넓이.
  static double overlapRatio(NormRect a, NormRect b) {
    final w = math.min(a.right, b.right) - math.max(a.x, b.x);
    final h = math.min(a.bottom, b.bottom) - math.max(a.y, b.y);
    if (w <= 0 || h <= 0) return 0;
    final small = math.min(a.w * a.h, b.w * b.h);
    return small <= 0 ? 0 : w * h / small;
  }

  /// 화면 크기를 모를 때(번역 순서 정하기) 이미지 기준으로 같은 규칙을 쓴다: 글자 높이가 이미지 높이의
  /// [minTextHeight] 미만이면 null(덮지 않을 줄), 아니면 점수(넓이 × 이미지 중앙과의 가까움).
  static double? imagePriority(Quad quad, ImageSize image) {
    final pts = [for (final p in quad.points) (p.x * image.width, p.y * image.height)];
    if (_textHeight(pts) < image.height * minTextHeight) return null;
    final xs = pts.map((e) => e.$1), ys = pts.map((e) => e.$2);
    final l = xs.reduce(math.min), r = xs.reduce(math.max), t = ys.reduce(math.min), b = ys.reduce(math.max);
    final dx = (l + r) / 2 - image.width / 2, dy = (t + b) / 2 - image.height / 2;
    final half = math.sqrt(image.width * image.width + image.height * image.height) / 2;
    return (r - l) * (b - t) * (1 - math.min(1.0, math.sqrt(dx * dx + dy * dy) / half));
  }

  static double _len((double, double) a, (double, double) b) => math.sqrt(math.pow(a.$1 - b.$1, 2) + math.pow(a.$2 - b.$2, 2));

  /// 판의 두 변(윗·아랫변 평균, 왼·오른변 평균) 중 짧은 쪽. 세로 간판이면 글자 폭이 된다.
  static double _textHeight(List<(double, double)> p) {
    final across = (_len(p[0], p[1]) + _len(p[3], p[2])) / 2;
    final down = (_len(p[0], p[3]) + _len(p[1], p[2])) / 2;
    return math.min(across, down);
  }

  static double _score(List<(double, double)> p, ViewMapping view) {
    final xs = p.map((e) => e.$1), ys = p.map((e) => e.$2);
    final l = xs.reduce(math.min), r = xs.reduce(math.max), t = ys.reduce(math.min), b = ys.reduce(math.max);
    final area = (r - l) * (b - t);
    final dx = (l + r) / 2 - view.viewWidth / 2, dy = (t + b) / 2 - view.viewHeight / 2;
    final halfDiagonal = math.sqrt(view.viewWidth * view.viewWidth + view.viewHeight * view.viewHeight) / 2;
    final closeness = 1 - math.min(1.0, math.sqrt(dx * dx + dy * dy) / halfDiagonal);
    return area * closeness;
  }
}
