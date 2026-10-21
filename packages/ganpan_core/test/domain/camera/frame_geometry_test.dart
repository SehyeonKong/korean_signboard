import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

void main() {
  group('ocrRotation(설계서 6.1)', () {
    test('후면 카메라, 센서 90°: 세로 0° → 90, 가로 왼쪽(90°) → 0, 거꾸로(180°) → 270, 가로 오른쪽(270°) → 180', () {
      expect(ocrRotation(sensorOrientation: 90, deviceRotation: 0), 90);
      expect(ocrRotation(sensorOrientation: 90, deviceRotation: 90), 0);
      expect(ocrRotation(sensorOrientation: 90, deviceRotation: 180), 270);
      expect(ocrRotation(sensorOrientation: 90, deviceRotation: 270), 180);
    });

    test('센서 270°(일부 기기)도 같은 식', () {
      expect(ocrRotation(sensorOrientation: 270, deviceRotation: 0), 270);
      expect(ocrRotation(sensorOrientation: 270, deviceRotation: 90), 180);
    });

    test('90의 배수가 아니면 ArgumentError', () {
      expect(() => ocrRotation(sensorOrientation: 45, deviceRotation: 0), throwsArgumentError);
      expect(() => ocrRotation(sensorOrientation: 90, deviceRotation: 30), throwsArgumentError);
    });
  });

  test('uprightSize: 90°·270°면 가로·세로를 바꾼다', () {
    expect(uprightSize(1280, 720, 0), const ImageSize(1280, 720));
    expect(uprightSize(1280, 720, 90), const ImageSize(720, 1280));
    expect(uprightSize(1280, 720, 180), const ImageSize(1280, 720));
    expect(uprightSize(1280, 720, 270), const ImageSize(720, 1280));
  });

  group('toUpright: ML Kit 꼭짓점(회전 전 프레임 좌표) → 똑바로 세운 좌표', () {
    const raw = ImageSize(1280, 720);

    test('0°는 그대로', () => expect(toUpright((100, 200), raw, 0), (100, 200)));

    test('90°: (x, y) → (H − y, x). 노트8 실측: "한국" 윗변이 y 549→306이면 세운 뒤 왼→오른쪽', () {
      expect(toUpright((232, 549), raw, 90), (171, 232));
      expect(toUpright((241, 306), raw, 90), (414, 241));
    });

    test('180°: (W − x, H − y)', () => expect(toUpright((100, 200), raw, 180), (1180, 520)));

    test('270°: (y, W − x)', () => expect(toUpright((100, 200), raw, 270), (200, 1180)));

    test('네 모서리는 세운 이미지의 네 모서리로 간다', () {
      for (final r in [0, 90, 180, 270]) {
        final up = uprightSize(raw.width, raw.height, r);
        for (final c in [(0, 0), (1280, 0), (1280, 720), (0, 720)]) {
          final (x, y) = toUpright(c, raw, r);
          expect(x == 0 || x == up.width, isTrue, reason: 'r=$r $c → x=$x');
          expect(y == 0 || y == up.height, isTrue, reason: 'r=$r $c → y=$y');
        }
      }
    });
  });

  group('Quad', () {
    test('픽셀 꼭짓점을 똑바로 세운 크기로 나눠 0~1로 만든다', () {
      final q = Quad.fromPixels([(72, 128), (360, 128), (360, 256), (72, 256)], const ImageSize(720, 1280));
      expect(q.tl, const NormPoint(0.1, 0.1));
      expect(q.br, const NormPoint(0.5, 0.2));
    });

    test('범위를 조금 넘는 꼭짓점은 0~1로 자른다', () {
      final q = Quad.fromPixels([(-10, 0), (800, 0), (800, 1300), (-10, 1300)], const ImageSize(720, 1280));
      expect(q.tl, const NormPoint(0, 0));
      expect(q.br, const NormPoint(1, 1));
    });

    test('꼭짓점이 4개가 아니면 ArgumentError', () {
      expect(() => Quad.fromPixels([(0, 0), (1, 1)], const ImageSize(10, 10)), throwsArgumentError);
    });

    test('외접 사각형과 기울기', () {
      const q = Quad(NormPoint(0.1, 0.2), NormPoint(0.5, 0.3), NormPoint(0.45, 0.5), NormPoint(0.05, 0.4));
      final b = q.bounds;
      expect((b.x, b.y, b.right, b.bottom), (0.05, 0.2, 0.5, 0.5));
      expect(b.w, closeTo(0.45, 1e-9));
      expect(q.angle, closeTo(0.24498, 1e-4)); // atan2(0.1, 0.4)
    });
  });

  test('RecognizedLine.box는 quad의 외접 사각형', () {
    final q = Quad.fromPixels([(0, 0), (100, 10), (100, 60), (0, 50)], const ImageSize(200, 100));
    final line = RecognizedLine('약국', q, confidence: 0.9);
    expect(line.box, const NormRect(x: 0, y: 0, w: 0.5, h: 0.6));
  });
}
