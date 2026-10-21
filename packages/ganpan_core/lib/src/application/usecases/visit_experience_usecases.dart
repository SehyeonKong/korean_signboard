import '../../domain/study/visit_experience.dart';
import '../ports/dictionary_repository.dart';
import '../ports/review_scheduler.dart';
import '../ports/study_repository.dart';
import '../ports/system.dart';

/// 방문 경험 적용(PRD FR-ONBOARD-04·05). repeat일 때만 상태를 바꾼다:
/// 아직 안 본 일반(정거장 없음) 기본 표지를 '이미 앎'(복습, 7일 뒤 만기)으로. 기록은 남기지 않는다.
/// 바꾼 카드 수를 돌려준다.
final class ApplyVisitExperience {
  const ApplyVisitExperience({
    required this.study,
    required this.dictionary,
    required this.scheduler,
    required this.clock,
  });

  static const knownInterval = Duration(days: 7);

  final StudyRepository study;
  final DictionaryRepository dictionary;
  final ReviewScheduler scheduler;
  final Clock clock;

  Future<int> call(VisitExperience visit) async {
    if (visit != VisitExperience.repeat) return 0;
    final now = clock.now();
    final entries = await dictionary.all();
    return study.transaction(() async {
      final states = await study.states();
      var changed = 0;
      for (final e in entries) {
        if (!e.basic || e.stopId != null || states.containsKey(e.id)) continue;
        await study.putState(scheduler.assumeKnown(e.id, now, knownInterval));
        changed++;
      }
      return changed;
    });
  }
}

/// 첫 실행 안내 완료. 건너뛰면 visit = null(once로 동작).
final class CompleteOnboarding {
  const CompleteOnboarding({required this.study, required this.applyVisit, required this.clock});

  final StudyRepository study;
  final ApplyVisitExperience applyVisit;
  final Clock clock;

  Future<void> call(VisitExperience? visit) async {
    await study.saveProfile(Profile(visit: visit, onboardedAt: clock.now()));
    if (visit != null) await applyVisit(visit);
  }
}

/// 설정 → Trips to Korea(FR-ONBOARD-03·05). 답을 저장하고 repeat이면 적용한다. 이미 쌓인 상태는 되돌리지 않는다.
final class SetVisitExperience {
  const SetVisitExperience({required this.study, required this.applyVisit});

  final StudyRepository study;
  final ApplyVisitExperience applyVisit;

  /// '이미 앎'으로 바꾼 카드 수.
  Future<int> call(VisitExperience visit) async {
    final p = await study.profile();
    await study.saveProfile(Profile(visit: visit, onboardedAt: p.onboardedAt));
    return applyVisit(visit);
  }
}
