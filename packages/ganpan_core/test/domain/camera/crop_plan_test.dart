import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

void main() {
  const up = ImageSize(720, 1280);

  test('긴 변의 20% 여백, 키워드 상자는 크롭 안 좌표', () {
    // 상자 360×72 px at (180, 640)
    final p = CropPlan.of(const NormRect(x: .25, y: .5, w: .5, h: .05625), up);
    expect((p.left, p.top, p.width, p.height), (108, 568, 504, 216));
    expect((p.outWidth, p.outHeight), (504, 216));
    expect(p.keywordBox.x, closeTo(72 / 504, 1e-9));
    expect(p.keywordBox.y, closeTo(72 / 216, 1e-9));
    expect(p.keywordBox.w, closeTo(360 / 504, 1e-9));
    expect(p.keywordBox.h, closeTo(72 / 216, 1e-9));
  });

  test('가장자리에서 잘리고 상자는 0~1 안', () {
    final p = CropPlan.of(const NormRect(x: 0, y: 0, w: .9, h: .1), up);
    expect((p.left, p.top), (0, 0));
    expect(p.left + p.width, lessThanOrEqualTo(720));
    expect(p.keywordBox.x, 0);
    expect(p.keywordBox.right, lessThanOrEqualTo(1 + 1e-9));
    expect(p.keywordBox.bottom, lessThanOrEqualTo(1 + 1e-9));
  });

  test('긴 변 1024 넘으면 줄이고, 작으면 키우지 않는다', () {
    final big = CropPlan.of(const NormRect(x: .1, y: .1, w: .8, h: .8), const ImageSize(1920, 1920));
    expect(big.outWidth, 1024);
    expect(big.outHeight, 1024);
    final small = CropPlan.of(const NormRect(x: .5, y: .5, w: .01, h: .01), up);
    expect(small.outWidth, small.width);
  });

  test('source: 결과 픽셀 → 원본 픽셀(축소 시 균등), 범위 안', () {
    final p = CropPlan.of(const NormRect(x: .1, y: .1, w: .8, h: .8), const ImageSize(2048, 2048));
    expect(p.outWidth, 1024);
    expect(p.source(0, 0), (p.left + 1, p.top + 1));
    final (x, y) = p.source(p.outWidth - 1, p.outHeight - 1);
    expect(x, lessThan(p.left + p.width));
    expect(y, lessThan(p.top + p.height));
  });
}
