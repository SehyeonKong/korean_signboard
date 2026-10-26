import 'dart:math' as math;

import '../dictionary/image_asset.dart';
import 'recognized_line.dart';

/// 정규화 좌표 → 화면 좌표(설계서 3.5). 프리뷰가 BoxFit.cover라 같은 식으로 확대하고 가운데 기준으로 잘라낸다.
/// 후면 카메라만 써서 좌우 반전은 없다.
final class ViewMapping {
  ViewMapping._(this.image, this.viewWidth, this.viewHeight, this.scale, this.dx, this.dy);

  factory ViewMapping.cover(ImageSize image, double viewWidth, double viewHeight) {
    if (image.width <= 0 || image.height <= 0) throw ArgumentError.value(image, 'image', '크기는 0보다 커야 한다');
    if (viewWidth <= 0 || viewHeight <= 0) {
      throw ArgumentError.value((viewWidth, viewHeight), 'view', '크기는 0보다 커야 한다');
    }
    final scale = math.max(viewWidth / image.width, viewHeight / image.height);
    return ViewMapping._(
      image,
      viewWidth,
      viewHeight,
      scale,
      (viewWidth - image.width * scale) / 2,
      (viewHeight - image.height * scale) / 2,
    );
  }

  /// 똑바로 세운 이미지 크기.
  final ImageSize image;
  final double viewWidth;
  final double viewHeight;
  final double scale;

  /// 잘린 만큼의 이동(cover면 0 이하).
  final double dx;
  final double dy;

  (double, double) map(NormPoint p) => (p.x * image.width * scale + dx, p.y * image.height * scale + dy);

  List<(double, double)> mapQuad(Quad q) => [for (final p in q.points) map(p)];

  /// 상자가 화면에 조금이라도 보이는지(잘린 가장자리 밖이면 덮을 필요가 없다).
  bool isVisible(NormRect r) {
    final (l, t) = map(NormPoint(r.x, r.y));
    final (rr, b) = map(NormPoint(r.right, r.bottom));
    return rr > 0 && b > 0 && l < viewWidth && t < viewHeight;
  }
}
