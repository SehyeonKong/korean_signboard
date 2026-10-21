import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

List<Rgb> same(Rgb c, int n) => List.filled(n, c);

void main() {
  const white = Rgb(250, 250, 250), red = Rgb(214, 40, 40), neonBg = Rgb(20, 18, 40), black = Rgb(17, 17, 17);

  group('AC-40: 판 글자와 판 색 대비 4.5 이상', () {
    test('흰 바탕 검은 글씨 → 흰 판, 어두운 글자', () {
      final s = PlateStyle.from([same(white, 40), same(white, 40), same(white, 40)]);
      expect(s.plate, white);
      expect(s.text, black);
      expect(s.contrast, greaterThanOrEqualTo(4.5));
    });

    test('빨간 바탕 흰 글씨 → 빨간 계열 판, 대비 4.5 이상', () {
      final s = PlateStyle.from([same(red, 40), same(red, 40), same(red, 40)]);
      expect(s.contrast, greaterThanOrEqualTo(4.5));
      expect(s.plate.r, greaterThan(s.plate.g), reason: '빨간 기운은 남는다');
    });

    test('네온(어두운 바탕) → 어두운 판, 흰 글자', () {
      final s = PlateStyle.from([same(neonBg, 40), same(neonBg, 40), same(neonBg, 40)]);
      expect(s.text, const Rgb(255, 255, 255));
      expect(s.contrast, greaterThanOrEqualTo(4.5));
    });

    test('중간 회색(두 글자색 다 4.5 미만)은 명도를 옮겨 맞춘다', () {
      const gray = Rgb(119, 119, 119);
      expect(gray.contrast(const Rgb(255, 255, 255)), lessThan(4.5));
      expect(gray.contrast(black), lessThan(4.5));
      final s = PlateStyle.from([same(gray, 40)]);
      expect(s.contrast, greaterThanOrEqualTo(4.5));
      expect(s.plate, isNot(gray));
    });
  });

  test('가장 고른 고리의 중앙값을 쓴다(글자 테두리가 섞인 안쪽 고리 무시)', () {
    final noisy = [for (var i = 0; i < 40; i++) i.isEven ? const Rgb(255, 255, 0) : const Rgb(0, 0, 0)];
    final even = [for (var i = 0; i < 40; i++) Rgb(30 + i % 3, 120, 60)];
    final s = PlateStyle.from([noisy, even, noisy]);
    expect(s.plate, const Rgb(31, 120, 60));
  });

  test('중앙값이라 튀는 값 몇 개는 무시한다', () {
    final ring = [...same(const Rgb(0, 90, 200), 30), ...same(const Rgb(255, 255, 255), 5)];
    expect(PlateStyle.from([ring]).plate, const Rgb(0, 90, 200));
  });

  test('표본이 8개 미만인 고리는 빼고, 쓸 고리가 없으면 반투명 검정 + 흰 글자', () {
    final s = PlateStyle.from([same(white, 7), const []]);
    expect(s.plate, const Rgb(0, 0, 0));
    expect(s.opacity, 0.72);
    expect(s.text, const Rgb(255, 255, 255));
    expect(PlateStyle.from([same(white, 7), same(red, 8)]).opacity, 1);
  });
}
