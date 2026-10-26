import 'dart:typed_data';

import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

/// 한 색으로 채운 NV21(가로 [w], 세로 [h]). [inside]면 그 픽셀은 [fg].
Nv21Image solid(int w, int h, (int, int, int) bg, {(int, int, int)? fg, bool Function(int x, int y)? inside}) {
  final b = Uint8List(w * h * 3 ~/ 2);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final c = inside != null && inside(x, y) ? fg! : bg;
      b[y * w + x] = c.$1;
      final i = w * h + (y >> 1) * w + (x & ~1);
      b[i] = c.$3; // V
      b[i + 1] = c.$2; // U
    }
  }
  return Nv21Image(b, w, h);
}

void main() {
  group('YUV → RGB(BT.601 전 범위)', () {
    test('회색', () => expect(yuvToRgb(128, 128, 128), const Rgb(128, 128, 128)));
    test('빨강 계열', () {
      final c = yuvToRgb(76, 85, 255);
      expect(c.r, greaterThan(240));
      expect(c.g, lessThan(10));
    });
  });

  test('fromUpright는 toUpright의 역', () {
    const raw = ImageSize(1280, 720);
    for (final r in [0, 90, 180, 270]) {
      for (final p in [(0, 0), (100, 200), (1279, 719)]) {
        expect(fromUpright(toUpright(p, raw, r), raw, r), p, reason: 'r=$r $p');
      }
    }
  });

  test('Nv21Image.pixel', () {
    final img = solid(8, 4, (128, 128, 128));
    expect(img.pixel(3, 2), const Rgb(128, 128, 128));
  });

  test('고리 3개를 줄 바깥에서 뽑는다(가운데 글자 색은 안 섞임)', () {
    // 회전 0, 64×64, 가운데 [24,40)×[28,36) 사각형이 글자(흰색), 나머지 파랑
    final img = solid(64, 64, (41, 240, 110), fg: (255, 128, 128), inside: (x, y) => x >= 24 && x < 40 && y >= 28 && y < 36);
    const q = Quad(NormPoint(24 / 64, 28 / 64), NormPoint(40 / 64, 28 / 64), NormPoint(40 / 64, 36 / 64), NormPoint(24 / 64, 36 / 64));
    final rings = RingSampler.sample(img, q, rotation: 0);
    expect(rings, hasLength(3));
    for (final ring in rings) {
      expect(ring, isNotEmpty);
      expect(ring.length, lessThanOrEqualTo(64));
      expect(ring.every((c) => c.b > 200 && c.r < 60), isTrue, reason: '모두 바탕색(파랑)');
    }
  });

  test('회전 90°: 세운 좌표의 고리를 원래 프레임에서 읽는다', () {
    // 원래 프레임 64×32, 세운 이미지 32×64. 원래 프레임 왼쪽 절반 빨강, 오른쪽 절반 파랑.
    // 90°: 세운 (u, v) = (H − y, x) → 원래 x = v. 세운 이미지 위쪽(v 작음) = 원래 왼쪽 = 빨강.
    final img = solid(64, 32, (41, 240, 110), fg: (76, 85, 255), inside: (x, y) => x < 32);
    const top = Quad(NormPoint(0.3, 0.2), NormPoint(0.7, 0.2), NormPoint(0.7, 0.25), NormPoint(0.3, 0.25));
    final ring = RingSampler.sample(img, top, rotation: 90).first;
    expect(ring.every((c) => c.r > 200), isTrue);
  });

  test('이미지 밖으로 나간 점은 버린다', () {
    final img = solid(32, 32, (128, 128, 128));
    const edge = Quad(NormPoint(0, 0), NormPoint(0.5, 0), NormPoint(0.5, 0.2), NormPoint(0, 0.2));
    final rings = RingSampler.sample(img, edge, rotation: 0);
    expect(rings.every((r) => r.length < 64), isTrue);
  });
}
