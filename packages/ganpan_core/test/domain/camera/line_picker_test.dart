import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

/// 세운 이미지 720×1280을 화면 360×640에 cover(비율 같음, 0.5배).
final _m = ViewMapping.cover(const ImageSize(720, 1280), 360, 640);

PickCandidate cand(int id, String text, double x, double y, double w, double h, {bool matched = false}) => PickCandidate(
      id,
      text,
      Quad(NormPoint(x, y), NormPoint(x + w, y), NormPoint(x + w, y + h), NormPoint(x, y + h)),
      matched: matched,
    );

List<int> ids(List<PickCandidate> l) => [for (final c in l) c.id];

void main() {
  test('한글이 한 글자도 없는 줄은 뺀다', () {
    final out = LinePicker.pick([cand(1, 'GS25', 0.3, 0.4, 0.3, 0.05), cand(2, 'GS25 편의점', 0.3, 0.5, 0.3, 0.05)], _m);
    expect(ids(out), [2]);
  });

  test('글자 높이가 화면 높이의 2.5% 미만이면 뺀다', () {
    // 화면 높이 640 → 16px. 높이 0.024 × 640 = 15.4px(뺌), 0.026 → 16.6px(남김)
    final out = LinePicker.pick([cand(1, '작은글', 0.3, 0.4, 0.3, 0.024), cand(2, '큰글', 0.3, 0.5, 0.3, 0.026)], _m);
    expect(ids(out), [2]);
  });

  test('세로 간판은 짧은 변(글자 폭)을 글자 높이로 본다', () {
    final out = LinePicker.pick([cand(1, '세로간판', 0.45, 0.2, 0.06, 0.4)], _m);
    expect(ids(out), [1]);
  });

  test('화면 밖으로 잘린 줄은 뺀다', () {
    final wide = ViewMapping.cover(const ImageSize(720, 1280), 400, 1000); // 좌우 81px 잘림
    expect(LinePicker.pick([cand(1, '약국', 0.0, 0.4, 0.1, 0.05)], wide), isEmpty);
  });

  test('점수 = 넓이 × 화면 중앙과의 가까움', () {
    final center = cand(1, '가운데', 0.35, 0.45, 0.3, 0.1);
    final corner = cand(2, '구석', 0.0, 0.0, 0.3, 0.1);
    final bigCorner = cand(3, '큰구석', 0.0, 0.85, 0.6, 0.15);
    expect(ids(LinePicker.pick([corner, center, bigCorner], _m)), [1, 3, 2]);
  });

  test('사전에 맞은 줄이 점수와 상관없이 먼저(AC-38)', () {
    final out = LinePicker.pick([cand(1, '가운데', 0.35, 0.45, 0.3, 0.1), cand(2, '약국', 0.0, 0.0, 0.2, 0.05, matched: true)], _m);
    expect(ids(out), [2, 1]);
  });

  test('한 프레임 한글 줄 15개(작은 글자 3개) → 10개, 작은 글자 제외, 사전 줄 포함(AC-38)', () {
    final lines = [
      for (var i = 0; i < 12; i++) cand(i, '가게$i', 0.1, 0.05 + i * 0.07, 0.3 + i * 0.01, 0.05, matched: i == 11),
      for (var i = 12; i < 15; i++) cand(i, '작은$i', 0.5, 0.1 + i * 0.02, 0.4, 0.01),
    ];
    final out = LinePicker.pick(lines, _m);
    expect(out, hasLength(10));
    expect(ids(out).first, 11);
    expect(ids(out).any((id) => id >= 12), isFalse);
  });

  test('같은 자리를 전체·일부로 두 번 읽으면 앞선 줄(사전 줄·큰 줄)만 남긴다(노트8 한솥)', () {
    final whole = cand(1, '한솥', 0.2, 0.3, 0.5, 0.08, matched: true);
    final part = cand(2, '한', 0.3, 0.3, 0.15, 0.08);
    final other = cand(3, '김밥', 0.2, 0.6, 0.4, 0.08);
    expect(ids(LinePicker.pick([part, whole, other], _m)), [1, 3]);
  });

  test('overlapRatio: 작은 상자 기준, 안 겹치면 0', () {
    const a = NormRect(x: 0, y: 0, w: 0.4, h: 0.2), b = NormRect(x: 0.2, y: 0, w: 0.4, h: 0.2);
    expect(LinePicker.overlapRatio(a, b), closeTo(0.5, 1e-9));
    expect(LinePicker.overlapRatio(a, const NormRect(x: 0.5, y: 0.5, w: 0.1, h: 0.1)), 0);
    expect(LinePicker.overlapRatio(a, const NormRect(x: 0.1, y: 0.05, w: 0.1, h: 0.1)), closeTo(1, 1e-9));
  });

  test('일시정지 프레임은 개수 제한 없음(maxLines: null)', () {
    final lines = [for (var i = 0; i < 14; i++) cand(i, '가게$i', 0.1, 0.02 + i * 0.07, 0.3, 0.05)];
    expect(LinePicker.pick(lines, _m, maxLines: null), hasLength(14));
  });

  test('imagePriority: 작은 글자는 null, 크고 가운데일수록 높다', () {
    const img = ImageSize(720, 1280);
    Quad q(double x, double y, double w, double h) =>
        Quad(NormPoint(x, y), NormPoint(x + w, y), NormPoint(x + w, y + h), NormPoint(x, y + h));
    expect(LinePicker.imagePriority(q(0.3, 0.4, 0.3, 0.02), img), isNull);
    final center = LinePicker.imagePriority(q(0.35, 0.45, 0.3, 0.05), img)!;
    final corner = LinePicker.imagePriority(q(0, 0, 0.3, 0.05), img)!;
    final bigCenter = LinePicker.imagePriority(q(0.25, 0.45, 0.5, 0.08), img)!;
    expect(bigCenter, greaterThan(center));
    expect(center, greaterThan(corner));
  });

  test('겹친 두 줄이면 이미 보여주던 줄을 계속 고른다(점수가 조금 바뀌어도 판이 번갈아 바뀌지 않게, 10/27)', () {
    final shown = cand(1, '한솥도시락', 0.3, 0.4, 0.3, 0.06);
    final bigger = cand(2, '한솥도시릭', 0.29, 0.39, 0.33, 0.07); // 이번 프레임에 조금 더 크게 읽힘
    expect(ids(LinePicker.pick([shown, bigger], _m)), [2], reason: '선호 없음: 점수 큰 쪽');
    expect(ids(LinePicker.pick([shown, bigger], _m, keep: {1})), [1]);
  });

  test('사전에 맞은 줄은 보여주던 줄보다 먼저다', () {
    final shown = cand(1, '한솔', 0.3, 0.4, 0.3, 0.06);
    final dict = cand(2, '한솥', 0.3, 0.4, 0.3, 0.06, matched: true);
    expect(ids(LinePicker.pick([shown, dict], _m, keep: {1})), [2]);
  });
}
