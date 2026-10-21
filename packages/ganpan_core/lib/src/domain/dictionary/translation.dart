import '../common/json_read.dart';

final class Translation {
  const Translation({required this.label, required this.meaning, required this.sentence});

  factory Translation.fromJson(Map<String, Object?> json) {
    final j = JsonRead(json);
    return Translation(label: j.req('label'), meaning: j.req('meaning'), sentence: j.req('sentence'));
  }

  /// 짧은 이름(3단어 이내). 정확 일치 판, 비슷한 간판 목록, 퀴즈 보기에 쓴다. 예: "Snack bar"
  final String label;

  /// 설명 1~2문장.
  final String meaning;

  /// 한국어 한 문장의 번역.
  final String sentence;

  Map<String, Object?> toJson() => {'label': label, 'meaning': meaning, 'sentence': sentence};

  @override
  bool operator ==(Object other) =>
      other is Translation && other.label == label && other.meaning == meaning && other.sentence == sentence;

  @override
  int get hashCode => Object.hash(label, meaning, sentence);
}
