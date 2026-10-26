import 'dart:isolate';
import 'dart:typed_data';

import 'package:ganpan_core/ganpan_core.dart';
import 'package:image/image.dart' as img;

/// NV21 프레임 → 회전 → 크롭 → 축소 → JPEG(설계서 6.2). 결과 픽셀마다 원본 한 점만 YUV → RGB로 바꾼다
/// (프레임 전체 변환 없음). 무거운 일이라 isolate에서 돈다.
abstract final class Cropper {
  static const quality = 80;

  static Future<CroppedPhoto> crop(Nv21Image frame, int rotation, NormRect box) {
    final up = uprightSize(frame.width, frame.height, rotation);
    final plan = CropPlan.of(box, up);
    return Isolate.run(() => CroppedPhoto(encode(frame, rotation, plan), plan.keywordBox));
  }

  /// 동기 버전(테스트·isolate 안).
  static Uint8List encode(Nv21Image frame, int rotation, CropPlan plan) {
    final raw = ImageSize(frame.width, frame.height);
    final out = img.Image(width: plan.outWidth, height: plan.outHeight);
    for (var oy = 0; oy < plan.outHeight; oy++) {
      for (var ox = 0; ox < plan.outWidth; ox++) {
        final (ux, uy) = plan.source(ox, oy);
        final (x, y) = fromUpright((ux, uy), raw, rotation);
        final c = frame.pixel(x.toInt().clamp(0, raw.width - 1), y.toInt().clamp(0, raw.height - 1));
        out.setPixelRgb(ox, oy, c.r, c.g, c.b);
      }
    }
    return img.encodeJpg(out, quality: quality);
  }
}
