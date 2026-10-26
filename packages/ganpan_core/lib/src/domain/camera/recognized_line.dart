import 'dart:math' as math;

import '../dictionary/image_asset.dart';

/// 이미지 크기(픽셀). core는 dart:ui의 Size를 쓰지 않는다.
final class ImageSize {
  const ImageSize(this.width, this.height);

  final int width;
  final int height;

  @override
  bool operator ==(Object other) => other is ImageSize && other.width == width && other.height == height;

  @override
  int get hashCode => Object.hash(width, height);

  @override
  String toString() => '${width}x$height';
}

/// 0~1로 정규화한 점(똑바로 세운 이미지 기준, 설계서 3.5).
final class NormPoint {
  const NormPoint(this.x, this.y);

  final double x;
  final double y;

  @override
  bool operator ==(Object other) => other is NormPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => '(${x.toStringAsFixed(3)}, ${y.toStringAsFixed(3)})';
}

/// 줄의 네 꼭짓점(ML Kit cornerPoints: 왼쪽 위부터 시계 방향).
final class Quad {
  const Quad(this.tl, this.tr, this.br, this.bl);

  /// 픽셀 꼭짓점 4개를 똑바로 세운 이미지 크기([upright])로 나눠 정규화한다. 범위 밖은 0~1로 자른다.
  factory Quad.fromPixels(List<(num, num)> corners, ImageSize upright) {
    if (corners.length != 4) throw ArgumentError.value(corners.length, 'corners', '꼭짓점은 4개');
    NormPoint n((num, num) p) => NormPoint(
          (p.$1 / upright.width).clamp(0.0, 1.0).toDouble(),
          (p.$2 / upright.height).clamp(0.0, 1.0).toDouble(),
        );
    return Quad(n(corners[0]), n(corners[1]), n(corners[2]), n(corners[3]));
  }

  final NormPoint tl;
  final NormPoint tr;
  final NormPoint br;
  final NormPoint bl;

  List<NormPoint> get points => [tl, tr, br, bl];

  NormRect get bounds {
    final xs = points.map((p) => p.x), ys = points.map((p) => p.y);
    final x = xs.reduce(math.min), y = ys.reduce(math.min);
    return NormRect(x: x, y: y, w: xs.reduce(math.max) - x, h: ys.reduce(math.max) - y);
  }

  /// 윗변 기울기(라디안). 판은 같은 각도로 돌려 그린다.
  double get angle => math.atan2(tr.y - tl.y, tr.x - tl.x);

  @override
  bool operator ==(Object other) => other is Quad && other.tl == tl && other.tr == tr && other.br == br && other.bl == bl;

  @override
  int get hashCode => Object.hash(tl, tr, br, bl);

  @override
  String toString() => 'Quad($tl $tr $br $bl)';
}

/// OCR이 읽은 한 줄(ML Kit TextLine).
final class RecognizedLine {
  RecognizedLine(this.text, this.quad, {this.confidence}) : box = quad.bounds;

  final String text;
  final Quad quad;
  final NormRect box;
  final double? confidence;

  @override
  String toString() => 'RecognizedLine($text, $box)';
}

/// 한 프레임의 인식 결과. [timestamp]는 카메라를 켠 뒤 지난 시간(추적기는 이것만 시간으로 쓴다).
final class FrameResult {
  const FrameResult(this.timestamp, this.lines, this.imageSize);

  final Duration timestamp;
  final List<RecognizedLine> lines;

  /// 똑바로 세운 이미지 크기.
  final ImageSize imageSize;
}
