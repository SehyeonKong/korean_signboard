import 'dart:math' as math;

/// [TextFit.fit] 결과. [width]·[height]는 넓히거나 늘린 뒤의 판 크기.
final class FitResult {
  const FitResult(this.size, this.lines, this.width, this.height, {this.ellipsis = false});

  final double size;
  final List<String> lines;
  final double width;
  final double height;
  final bool ellipsis;

  @override
  String toString() => 'FitResult($size, $lines, ${width.toStringAsFixed(1)}x${height.toStringAsFixed(1)}${ellipsis ? ', …' : ''})';
}

/// 판에 번역문 맞추기(PRD FR-OVERLAY-03, 설계서 3.5, 프로토타입 fitText). 글자 폭은 [widthOf]로 주입한다.
abstract final class TextFit {
  static const minSize = 11.0;
  static const lineHeight = 1.12;

  /// 두 상자 크기가 가로·세로 모두 [tolerance] 안에서만 다르면 true. OCR 상자는 가만히 있어도 프레임마다 조금씩
  /// 달라서, 그때마다 다시 맞추면 판 글자 크기·줄바꿈이 계속 바뀐다(사용자 보고 2026-10-27).
  static bool sameBox(double w0, double h0, double w1, double h1, {double tolerance = 0.2}) {
    bool near(double a, double b) => a > 0 && b > 0 && (a - b).abs() <= a * tolerance;
    return near(w0, w1) && near(h0, h1);
  }

  static FitResult fit(String text, double w, double h, double Function(String s, double size) widthOf) {
    final tall = h > w * 1.5;
    final maxW = w * (tall ? 2.2 : 1.6);
    final pad = math.max(2.0, math.min(w, h) * 0.06);
    final start = math.min(64.0, (tall ? w * 0.6 : h * 0.8).floorToDouble());
    final floor = math.max(minSize, ((tall ? w : h) * 0.5).floorToDouble());
    final many = tall ? 9 : 1;

    // 판 폭 [width] 안에 [maxLines]줄 이하로 들어가면 (줄들, 필요한 높이, 내용 폭).
    (List<String>, double, double)? tryFit(double size, double width, int maxLines) {
      final lines = _wrap(text, size, width - pad * 2, widthOf);
      if (lines == null || lines.length > maxLines) return null;
      final need = lines.length * size * lineHeight + pad;
      final content = lines.map((l) => widthOf(l, size)).reduce(math.max) + pad * 2;
      return (lines, need, content);
    }

    // ① 원래 폭에서 바닥 크기까지
    for (var s = start; s >= floor; s--) {
      final r = tryFit(s, w, many);
      if (r != null && r.$2 <= h) return FitResult(s, r.$1, w, h);
    }
    // ② 판을 넓혀서 같은 크기 범위
    for (var s = start; s >= floor; s--) {
      final r = tryFit(s, maxW, many);
      if (r != null && r.$2 <= h) return FitResult(s, r.$1, math.max(w, r.$3), h);
    }
    // ③ 11까지 줄이고 두 줄(세로 간판은 여러 줄), 판 높이를 1.5배까지 늘림
    for (var s = floor; s >= minSize; s--) {
      final r = tryFit(s, maxW, tall ? 9 : 2);
      if (r != null && r.$2 <= h * 1.5) return FitResult(s, r.$1, math.max(w, r.$3), math.max(h, r.$2));
    }
    // 말줄임
    final avail = maxW - pad * 2;
    final maxLines = tall ? 9 : 2;
    final lines = _wrap(text, minSize, avail, widthOf, breakAll: true)!;
    final kept = lines.take(maxLines).toList();
    if (lines.length > maxLines || widthOf(kept.last, minSize) > avail) {
      var last = kept.last;
      while (last.isNotEmpty && widthOf('${last.trimRight()}…', minSize) > avail) {
        last = last.substring(0, last.length - 1);
      }
      kept[kept.length - 1] = '${last.trimRight()}…';
    }
    final need = kept.length * minSize * lineHeight + pad;
    return FitResult(minSize, kept, maxW, math.max(h, need), ellipsis: true);
  }

  static final _cjk = RegExp(r'[぀-ヿ㐀-鿿가-힣豈-﫿]');

  /// 단어 경계로 줄을 나눈다. 한 단어가 [maxW]를 넘으면 CJK(띄어쓰기 없는 글)는 글자 단위로 나누고,
  /// 라틴 단어는 실패(null). [breakAll]이면 라틴 단어도 글자 단위로 나눈다(말줄임용).
  static List<String>? _wrap(String text, double size, double maxW, double Function(String, double) widthOf,
      {bool breakAll = false}) {
    final out = <String>[];
    var cur = '';
    for (final word in text.split(RegExp(r'\s+')).where((x) => x.isNotEmpty)) {
      final joined = cur.isEmpty ? word : '$cur $word';
      if (widthOf(joined, size) <= maxW) {
        cur = joined;
        continue;
      }
      if (cur.isNotEmpty) out.add(cur);
      cur = '';
      if (widthOf(word, size) <= maxW) {
        cur = word;
        continue;
      }
      if (!breakAll && !_cjk.hasMatch(word)) return null;
      for (final ch in word.runes.map(String.fromCharCode)) {
        if (cur.isNotEmpty && widthOf(cur + ch, size) > maxW) {
          out.add(cur);
          cur = '';
        }
        cur += ch;
      }
    }
    if (cur.isNotEmpty) out.add(cur);
    return out.isEmpty ? [''] : out;
  }
}
