import '../../domain/stats/stats.dart';
import '../../domain/study/review.dart';
import '../ports/study_repository.dart';
import '../ports/system.dart';

/// 설정 → 통계 내보내기(PRD 1.5 KPI, FR-SET-01). 기기 밖으로 보내지 않고 사용자가 복사해 가져간다.
final class ExportStats {
  const ExportStats({required this.study, required this.clock, required this.appVersion});

  final StudyRepository study;
  final Clock clock;
  final String appVersion;

  Future<Map<String, Object?>> call() async {
    final rounds = await study.rounds();
    final completed = rounds.where((r) => r.completed).length;
    final cards = await study.cards();
    final states = await study.states();
    final quiz = await study.quizLogs();
    final counters = await study.counters();
    var reviews = 0, again = 0;
    for (final id in states.keys) {
      for (final l in await study.logs(id)) {
        if (l.undone) continue;
        reviews++;
        if (l.rating == Rating.again) again++;
      }
    }
    double? ratio(int a, int b) => b == 0 ? null : double.parse((a / b).toStringAsFixed(3));
    final opened = counters[StatCounters.cameraDetailOpened] ?? 0;
    final added = counters[StatCounters.cameraAdded] ?? 0;
    return {
      'exportedAt': clock.now().toUtc().toIso8601String(),
      'appVersion': appVersion,
      'rounds': {'closed': rounds.length, 'completed': completed, 'completionRate': ratio(completed, rounds.length)},
      'reviews': {'total': reviews, 'again': again, 'againRate': ratio(again, reviews)},
      'cards': {
        'seen': states.length,
        'favorites': cards.values.where((c) => c.favorite).length,
        'myStreet': cards.values.where((c) => c.streetAddedAt != null).length,
        'removedFromDeck': cards.values.where((c) => !c.inDeck).length,
      },
      'camera': {'detailOpened': opened, 'added': added, 'addRate': ratio(added, opened)},
      'quiz': {'answered': quiz.length, 'correct': quiz.where((q) => q.correct).length},
      'unknownSaved': (await study.unknowns()).length,
    };
  }
}
