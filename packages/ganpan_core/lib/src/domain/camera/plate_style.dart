import 'dart:math' as math;

import '../common/rgb.dart';

/// 판 색과 글자 색(PRD FR-OVERLAY-02, 설계서 3.5).
final class PlateStyle {
  const PlateStyle(this.plate, this.text, {this.opacity = 1});

  /// 고리마다 채널별 중앙값과 중앙 절대 편차를 구해, 가장 고른 고리의 중앙값을 판 색으로 쓴다.
  /// 쓸 고리(표본 8개 이상)가 없으면 반투명 검정. 글자 색은 대비가 큰 쪽, 둘 다 4.5 미만이면
  /// 판 색을 글자 색 반대 방향으로 20%씩(최대 3회) 옮긴다.
  factory PlateStyle.from(List<List<Rgb>> rings) {
    (Rgb, int)? best;
    for (final ring in rings) {
      if (ring.length < minSamples) continue;
      final med = Rgb(_median(ring.map((c) => c.r)), _median(ring.map((c) => c.g)), _median(ring.map((c) => c.b)));
      final mad = _median(ring.map((c) => (c.r - med.r).abs())) +
          _median(ring.map((c) => (c.g - med.g).abs())) +
          _median(ring.map((c) => (c.b - med.b).abs()));
      if (best == null || mad < best.$2) best = (med, mad);
    }
    if (best == null) return const PlateStyle(Rgb(0, 0, 0), _light, opacity: 0.72);

    var plate = best.$1;
    final text = plate.contrast(_light) >= plate.contrast(_dark) ? _light : _dark;
    for (var i = 0; i < 3 && plate.contrast(text) < minContrast; i++) {
      plate = identical(text, _light) ? _scale(plate, 0.8) : _towardWhite(plate, 0.2);
    }
    return PlateStyle(plate, text);
  }

  static const _dark = Rgb(17, 17, 17), _light = Rgb(255, 255, 255);
  static const minContrast = 4.5;
  static const minSamples = 8;

  final Rgb plate;
  final Rgb text;

  /// 판 불투명도(표본이 없을 때 0.72).
  final double opacity;

  double get contrast => plate.contrast(text);

  static int _median(Iterable<int> v) {
    final s = v.toList()..sort();
    return s[s.length ~/ 2];
  }

  static Rgb _scale(Rgb c, double k) => Rgb((c.r * k).round(), (c.g * k).round(), (c.b * k).round());

  static Rgb _towardWhite(Rgb c, double k) =>
      Rgb(math.min(255, (c.r + (255 - c.r) * k).round()), math.min(255, (c.g + (255 - c.g) * k).round()),
          math.min(255, (c.b + (255 - c.b) * k).round()));
}
