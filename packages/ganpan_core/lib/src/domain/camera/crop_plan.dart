import 'dart:math' as math;

import '../dictionary/image_asset.dart';
import 'recognized_line.dart';

/// 덱 추가용 크롭 계획(설계서 6.2, 순수). 세운 이미지 픽셀 기준.
/// 키워드 상자에 긴 변의 [margin]만큼 사방 여백을 더해 자르고, 긴 변을 [maxSide] 이하로 줄인다(키우지 않음).
final class CropPlan {
  const CropPlan({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.outWidth,
    required this.outHeight,
    required this.keywordBox,
  });

  static CropPlan of(NormRect box, ImageSize upright, {double margin = 0.2, int maxSide = 1024}) {
    final bx = box.x * upright.width, by = box.y * upright.height;
    final bw = box.w * upright.width, bh = box.h * upright.height;
    final m = margin * math.max(bw, bh);
    final left = (bx - m).floor().clamp(0, upright.width - 1);
    final top = (by - m).floor().clamp(0, upright.height - 1);
    final right = (bx + bw + m).ceil().clamp(left + 1, upright.width);
    final bottom = (by + bh + m).ceil().clamp(top + 1, upright.height);
    final w = right - left, h = bottom - top;
    final scale = math.min(1.0, maxSide / math.max(w, h));
    double c(double v) => v.clamp(0.0, 1.0);
    final kx = c((bx - left) / w), ky = c((by - top) / h);
    return CropPlan(
      left: left,
      top: top,
      width: w,
      height: h,
      outWidth: math.max(1, (w * scale).round()),
      outHeight: math.max(1, (h * scale).round()),
      keywordBox: NormRect(
        x: kx,
        y: ky,
        w: math.max(1e-6, math.min(bw / w, 1 - kx)),
        h: math.max(1e-6, math.min(bh / h, 1 - ky)),
      ),
    );
  }

  /// 자를 영역(세운 이미지 픽셀).
  final int left, top, width, height;

  /// 결과 이미지 크기.
  final int outWidth, outHeight;

  /// 결과 이미지 안의 키워드 위치(카드 강조 상자).
  final NormRect keywordBox;

  /// 결과 픽셀 (ox, oy) → 세운 이미지 픽셀(가장 가까운 점).
  (int, int) source(int ox, int oy) => (
        math.min(left + width - 1, left + ((ox + 0.5) * width / outWidth).floor()),
        math.min(top + height - 1, top + ((oy + 0.5) * height / outHeight).floor()),
      );
}
