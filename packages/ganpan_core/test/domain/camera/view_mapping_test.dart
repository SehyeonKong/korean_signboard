import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

void main() {
  // 노트8: 세운 프레임 720×1280(9:16), 카메라 탭 화면 약 411×725dp(9:15.9).
  group('ViewMapping.cover(설계서 3.5)', () {
    test('비율이 같으면 그대로 늘린다', () {
      final m = ViewMapping.cover(const ImageSize(720, 1280), 360, 640);
      expect(m.scale, 0.5);
      expect(m.map(const NormPoint(0, 0)), (0.0, 0.0));
      expect(m.map(const NormPoint(1, 1)), (360.0, 640.0));
      expect(m.map(const NormPoint(0.5, 0.25)), (180.0, 160.0));
    });

    test('화면이 더 길쭉하면 높이에 맞추고 좌우를 잘라낸다(가운데 기준)', () {
      final m = ViewMapping.cover(const ImageSize(720, 1280), 400, 1000);
      // scale = max(400/720, 1000/1280) = 0.78125, 이미지 폭 562.5 → 좌우 각 81.25 잘림
      expect(m.scale, 0.78125);
      expect(m.map(const NormPoint(0, 0)), (-81.25, 0.0));
      expect(m.map(const NormPoint(1, 1)), (481.25, 1000.0));
      expect(m.map(const NormPoint(0.5, 0.5)), (200.0, 500.0));
    });

    test('화면이 더 넓적하면 폭에 맞추고 위아래를 잘라낸다', () {
      final m = ViewMapping.cover(const ImageSize(720, 1280), 720, 1080);
      expect(m.scale, 1);
      expect(m.map(const NormPoint(0, 0)), (0.0, -100.0));
      expect(m.map(const NormPoint(1, 1)), (720.0, 1180.0));
    });

    test('Quad는 꼭짓점마다 옮긴다(기울기 유지)', () {
      final m = ViewMapping.cover(const ImageSize(720, 1280), 360, 640);
      const q = Quad(NormPoint(0.1, 0.2), NormPoint(0.5, 0.3), NormPoint(0.45, 0.5), NormPoint(0.05, 0.4));
      expect(m.mapQuad(q), [(36.0, 128.0), (180.0, 192.0), (162.0, 320.0), (18.0, 256.0)]);
    });

    test('화면 밖으로 잘린 줄인지 판단한다', () {
      final m = ViewMapping.cover(const ImageSize(720, 1280), 400, 1000);
      expect(m.isVisible(const NormRect(x: 0.4, y: 0.4, w: 0.2, h: 0.1)), isTrue);
      expect(m.isVisible(const NormRect(x: 0, y: 0.4, w: 0.1, h: 0.1)), isFalse, reason: '왼쪽 잘린 81px 안');
      expect(m.isVisible(const NormRect(x: 0.05, y: 0.4, w: 0.2, h: 0.1)), isTrue, reason: '일부라도 보이면 보임');
    });

    test('크기가 0이면 ArgumentError', () {
      expect(() => ViewMapping.cover(const ImageSize(0, 10), 10, 10), throwsArgumentError);
      expect(() => ViewMapping.cover(const ImageSize(10, 10), 0, 10), throwsArgumentError);
    });
  });
}
