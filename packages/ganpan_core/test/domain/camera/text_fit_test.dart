import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

/// 고정 폭 가짜: 글자당 0.55em(설계서 3.5).
double w(String s, double size) => s.runes.length * size * 0.55;

void main() {
  test('넉넉하면 판 높이 × 0.8에서 시작해 그대로', () {
    final r = TextFit.fit('Pharmacy', 200, 40, w);
    expect(r.size, 32);
    expect(r.lines, ['Pharmacy']);
    expect((r.width, r.height), (200.0, 40.0));
    expect(r.ellipsis, isFalse);
  });

  test('① 원래 폭 안에서 판 높이 × 0.5까지 줄인다', () {
    // 폭 100, 높이 30(바닥 15): 'Snack bar'(9자) → 100 − 2×1.8 = 96.4 → 96.4/(9×0.55) = 19.5 → 19
    final r = TextFit.fit('Snack bar', 100, 30, w);
    expect(r.size, 19);
    expect(r.width, 100);
  });

  test('② 그래도 넘치면 판을 최대 1.6배 넓힌다(글자는 높이 × 0.5 이상 유지)', () {
    // 'Snack bar shop'(14자) 폭 100, 높이 40 → 바닥 20으로도 154 > 95.2 → 넓혀서 20
    final r = TextFit.fit('Snack bar shop', 100, 40, w);
    expect(r.size, greaterThanOrEqualTo(20));
    expect(r.width, greaterThan(100));
    expect(r.width, lessThanOrEqualTo(160));
    expect(r.lines, hasLength(1));
  });

  test('③ 넓혀도 넘치면 11까지 줄이고 두 줄(단어 경계), 판 높이를 늘린다', () {
    final r = TextFit.fit('Traditional herbal medicine clinic', 80, 24, w);
    expect(r.lines, ['Traditional herbal', 'medicine clinic']);
    expect(r.size, 12);
    expect(r.height, greaterThan(24));
  });

  test('그래도 넘치면 11에서 말줄임', () {
    final r = TextFit.fit('A very long machine translated sentence that will never fit in this tiny plate', 40, 14, w);
    expect(r.size, 11);
    expect(r.ellipsis, isTrue);
    expect(r.lines.last, endsWith('…'));
    for (final l in r.lines) {
      expect(w(l, r.size), lessThanOrEqualTo(r.width));
    }
  });

  test('띄어쓰기 없는 중국어는 글자 단위로 줄을 나눈다', () {
    final r = TextFit.fit('韩国传统韩医诊所和药店', 40, 20, w);
    expect(r.lines.length, greaterThanOrEqualTo(2));
    expect(r.lines.join(), '韩国传统韩医诊所和药店');
  });

  test('세로 간판(높이 > 폭 × 1.5): 판 폭 × 0.6에서 시작, 여러 줄', () {
    final r = TextFit.fit('Pharmacy open late', 40, 200, w);
    expect(r.size, lessThanOrEqualTo(24));
    expect(r.lines.length, greaterThan(1));
    expect(r.height, lessThanOrEqualTo(200));
  });

  test('상자 크기가 20% 안에서 흔들리면 같은 상자로 본다(글자 크기·줄바꿈을 다시 맞추지 않게, 10/27)', () {
    expect(TextFit.sameBox(200, 60, 220, 66), isTrue);
    expect(TextFit.sameBox(200, 60, 180, 56), isTrue);
    expect(TextFit.sameBox(200, 60, 250, 60), isFalse);
    expect(TextFit.sameBox(200, 60, 200, 40), isFalse);
  });
}
