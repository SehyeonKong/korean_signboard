import 'dart:math' as math;
import 'dart:typed_data';

import '../common/rgb.dart';
import 'frame_geometry.dart';
import 'recognized_line.dart';

/// NV21 프레임(행 간격 = 가로, Y 평면 다음에 VU가 번갈아). camerax가 nv21을 요청하면 이렇게 준다.
final class Nv21Image {
  const Nv21Image(this.bytes, this.width, this.height);

  final Uint8List bytes;
  final int width;
  final int height;

  Rgb pixel(int x, int y) {
    final i = width * height + (y >> 1) * width + (x & ~1);
    return yuvToRgb(bytes[y * width + x], bytes[i + 1], bytes[i]);
  }
}

/// BT.601 전 범위(JPEG) YUV → RGB.
Rgb yuvToRgb(int y, int u, int v) {
  int c(double x) => x.round().clamp(0, 255);
  return Rgb(
    c(y + 1.402 * (v - 128)),
    c(y - 0.344136 * (u - 128) - 0.714136 * (v - 128)),
    c(y + 1.772 * (u - 128)),
  );
}

/// [toUpright]의 역: 세운 이미지 좌표 → 회전 전 프레임([raw]) 좌표.
(num, num) fromUpright((num, num) p, ImageSize raw, int rotation) {
  final (u, v) = p;
  return switch (rotation % 360) {
    0 => (u, v),
    90 => (v, raw.height - u),
    180 => (raw.width - u, raw.height - v),
    270 => (raw.width - v, u),
    _ => throw ArgumentError.value(rotation, 'rotation', '90의 배수'),
  };
}

/// 판 색용 고리 표본(설계서 3.5 PlateStyle, 6.10). 줄 quad 바깥, 짧은 변의 12% / 25% / 40% 떨어진 고리
/// 3개에서 둘레를 따라 고르게 최대 64점. 그 점만 YUV → RGB로 바꾼다(프레임 전체 변환 없음).
abstract final class RingSampler {
  static const offsets = [0.12, 0.25, 0.40];

  static List<List<Rgb>> sample(Nv21Image img, Quad quad, {required int rotation, int perRing = 64}) {
    final raw = ImageSize(img.width, img.height);
    final up = uprightSize(img.width, img.height, rotation);
    final c = [for (final p in quad.points) (p.x * up.width, p.y * up.height)];
    double len((double, double) a, (double, double) b) => math.sqrt(math.pow(a.$1 - b.$1, 2) + math.pow(a.$2 - b.$2, 2));
    final short = math.min((len(c[0], c[1]) + len(c[3], c[2])) / 2, (len(c[0], c[3]) + len(c[1], c[2])) / 2);
    final cx = c.map((p) => p.$1).reduce((a, b) => a + b) / 4, cy = c.map((p) => p.$2).reduce((a, b) => a + b) / 4;

    return [
      for (final k in offsets)
        [
          for (final (u, v) in _perimeter(_expand(c, short * k, cx, cy), perRing))
            if (u >= 0 && v >= 0 && u < up.width && v < up.height)
              _read(img, fromUpright((u.floor(), v.floor()), raw, rotation), raw),
        ],
    ];
  }

  static Rgb _read(Nv21Image img, (num, num) p, ImageSize raw) {
    final x = p.$1.toInt().clamp(0, raw.width - 1), y = p.$2.toInt().clamp(0, raw.height - 1);
    return img.pixel(x, y);
  }

  /// 각 변을 바깥 법선 방향으로 [d]만큼 민 다각형(직사각형에 가까운 quad 기준: 꼭짓점 + 두 인접 변 법선 × d).
  static List<(double, double)> _expand(List<(double, double)> c, double d, double cx, double cy) {
    (double, double) outward((double, double) a, (double, double) b) {
      final dx = b.$1 - a.$1, dy = b.$2 - a.$2;
      final l = math.sqrt(dx * dx + dy * dy);
      if (l == 0) return (0, 0);
      var n = (dy / l, -dx / l);
      final mx = (a.$1 + b.$1) / 2 - cx, my = (a.$2 + b.$2) / 2 - cy;
      if (n.$1 * mx + n.$2 * my < 0) n = (-n.$1, -n.$2);
      return n;
    }

    final normals = [for (var i = 0; i < 4; i++) outward(c[i], c[(i + 1) % 4])];
    return [
      for (var i = 0; i < 4; i++)
        (
          c[i].$1 + (normals[i].$1 + normals[(i + 3) % 4].$1) * d,
          c[i].$2 + (normals[i].$2 + normals[(i + 3) % 4].$2) * d,
        ),
    ];
  }

  /// 다각형 둘레를 따라 고르게 [n]점.
  static List<(double, double)> _perimeter(List<(double, double)> p, int n) {
    final seg = [for (var i = 0; i < p.length; i++) (p[i], p[(i + 1) % p.length])];
    double len(((double, double), (double, double)) s) => math.sqrt(math.pow(s.$2.$1 - s.$1.$1, 2) + math.pow(s.$2.$2 - s.$1.$2, 2));
    final total = seg.map(len).reduce((a, b) => a + b);
    if (total == 0) return const [];
    final out = <(double, double)>[];
    var si = 0, acc = 0.0;
    for (var k = 0; k < n; k++) {
      final t = total * k / n;
      while (acc + len(seg[si]) < t) {
        acc += len(seg[si]);
        si++;
      }
      final s = seg[si], f = len(s) == 0 ? 0.0 : (t - acc) / len(s);
      out.add((s.$1.$1 + (s.$2.$1 - s.$1.$1) * f, s.$1.$2 + (s.$2.$2 - s.$1.$2) * f));
    }
    return out;
  }
}
