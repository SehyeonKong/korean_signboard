import '../../domain/deck/deck_records.dart';
import '../../domain/quiz/quiz_builder.dart';
import '../ports/dictionary_repository.dart';
import '../ports/study_repository.dart';
import '../ports/system.dart';

/// 학습 간판 "?" → 4지선다(FR-QUIZ-02). 보기를 못 채우면 null.
final class BuildQuiz {
  const BuildQuiz({required this.dictionary, required this.random});

  final DictionaryRepository dictionary;
  final RandomSource random;

  Future<Quiz?> call(String entryId, {required String locale}) async {
    final answer = await dictionary.byId(entryId);
    if (answer == null) return null;
    return QuizBuilder.build(answer: answer, entries: await dictionary.all(), locale: locale, nextInt: random.nextInt);
  }
}

/// 답 기록. SRS에는 반영하지 않는다(FR-QUIZ-04). 맞았는지 돌려준다.
final class AnswerQuiz {
  const AnswerQuiz({required this.study, required this.clock, required this.ids});

  final StudyRepository study;
  final Clock clock;
  final IdGenerator ids;

  Future<bool> call(Quiz quiz, int index) async {
    final correct = quiz.isCorrect(index);
    await study.appendQuizLog(QuizLog(id: ids.newId(), entryId: quiz.entryId, correct: correct, answeredAt: clock.now()));
    return correct;
  }
}
