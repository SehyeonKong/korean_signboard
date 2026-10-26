import '../common/locale_pick.dart';
import '../dictionary/sign_entry.dart';

/// 4지선다 한 문제(FR-QUIZ-02). 보기는 entry id이고 화면이 label을 쓴다.
final class Quiz {
  const Quiz({required this.entryId, required this.optionIds, required this.correctIndex});

  final String entryId;
  final List<String> optionIds;
  final int correctIndex;

  bool isCorrect(int index) => index == correctIndex;
}

/// 퀴즈 보기 고르기(설계서 3.6, 순수).
/// 오답 3개는 정답과 다른 카테고리에서, label(지금 언어)이 서로·정답과 겹치지 않게 고른다.
/// 부족하면 같은 카테고리에서 label이 다른 것으로 채운다. 그래도 3개가 안 되면 null.
abstract final class QuizBuilder {
  static const optionCount = 4;

  /// [nextInt]: 0 이상 max 미만(RandomSource.nextInt). domain은 포트를 모르므로 함수로 받는다.
  static Quiz? build({
    required SignEntry answer,
    required List<SignEntry> entries,
    required String locale,
    required int Function(int max) nextInt,
  }) {
    String label(SignEntry e) => pickByLocale(e.translations, locale)?.label.trim().toLowerCase() ?? e.id;

    final used = <String>{label(answer)};
    final picks = <String>[];
    final others = [for (final e in entries) if (e.id != answer.id && e.categoryId != answer.categoryId) e];
    final same = [for (final e in entries) if (e.id != answer.id && e.categoryId == answer.categoryId) e];
    for (final pool in [others, same]) {
      while (picks.length < optionCount - 1 && pool.isNotEmpty) {
        final e = pool.removeAt(nextInt(pool.length));
        if (used.add(label(e))) picks.add(e.id);
      }
    }
    if (picks.length < optionCount - 1) return null;
    final correct = nextInt(optionCount);
    return Quiz(entryId: answer.id, optionIds: [...picks]..insert(correct, answer.id), correctIndex: correct);
  }
}
