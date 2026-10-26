import 'package:ganpan_content/ganpan_content.dart';
import 'package:test/test.dart';

void main() {
  test('예산 안이면 경고 없음', () {
    expect(sizeBudgetWarnings(audioBytes: audioBudgetBytes, imageBytes: imageBudgetBytes, imageCount: 322), isEmpty);
  });

  test('음성·사진이 넘으면 각각 경고, 사진은 평균 크기도 알려준다', () {
    final w = sizeBudgetWarnings(audioBytes: 11500000, imageBytes: 41200000, imageCount: 322);
    expect(w, ['음성 11.5MB > 예산 11.0MB', '사진 41.2MB(322장, 평균 127KB) > 예산 12.0MB']);
  });
}
