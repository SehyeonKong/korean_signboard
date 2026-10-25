/// 내장 팩 크기 예산(PRD NFR-SIZE-01, 설계서 6.1). 앱 전체 80MB 중 콘텐츠 몫.
/// MB는 flutter build 출력과 같은 10진(1MB = 1,000,000바이트).
const audioBudgetBytes = 11000000;
const imageBudgetBytes = 12000000;

/// 예산을 넘은 항목의 경고 문장. 넘지 않으면 빈 목록.
List<String> sizeBudgetWarnings({
  required int audioBytes,
  required int imageBytes,
  required int imageCount,
}) {
  String mb(int b) => (b / 1000000).toStringAsFixed(1);
  return [
    if (audioBytes > audioBudgetBytes) '음성 ${mb(audioBytes)}MB > 예산 ${mb(audioBudgetBytes)}MB',
    if (imageBytes > imageBudgetBytes)
      '사진 ${mb(imageBytes)}MB($imageCount장, 평균 ${imageBytes ~/ imageCount ~/ 1000}KB) > 예산 ${mb(imageBudgetBytes)}MB',
  ];
}
