import '../../domain/study/round.dart';
import '../../domain/study/round_planner.dart';
import '../../domain/trip/trip_progress.dart';
import '../ports/dictionary_repository.dart';
import '../ports/settings_repository.dart';
import '../ports/study_repository.dart';
import '../ports/system.dart';

/// 회차 시작 또는 이어하기(설계서 5장). 공부할 카드가 없으면 null(노선도에 "All caught up").
final class StartRound {
  const StartRound({
    required this.study,
    required this.dictionary,
    required this.settings,
    required this.clock,
    required this.ids,
  });

  final StudyRepository study;
  final DictionaryRepository dictionary;
  final SettingsRepository settings;
  final Clock clock;
  final IdGenerator ids;

  /// [replaceOpen]: 학습 범위를 바꿨을 때처럼 열린 회차를 버리고 새로 만든다.
  /// 버린 회차에 채점이 없었으면 번호를 그대로 쓴다.
  Future<Round?> call({bool replaceOpen = false}) async {
    final open = await study.openRound();
    if (open != null && !replaceOpen) return open;

    final now = clock.now();
    final stops = await dictionary.stops();
    final trip = await study.trip() ?? TripProgress.begin(stops, now);
    final priority = await study.priority();
    final queue = RoundPlanner.plan(
      entries: await dictionary.all(),
      catalog: await dictionary.categories(),
      cards: await study.cards(),
      states: await study.states(),
      scope: (await settings.load()).studyScope,
      stopOrder: stops.ids,
      currentStopId: trip.currentStopId,
      reachedStopIds: trip.reachedStopIds,
      now: now,
      visit: (await study.profile()).effectiveVisit,
      freeTravel: trip.revisiting,
      priority: priority,
    );

    return study.transaction(() async {
      if (open != null) await study.closeRound(open.id, now);
      if (queue.isEmpty) {
        await study.saveTrip(trip);
        return null;
      }
      final keepNo = open != null && open.firstPass.isEmpty;
      final no = keepNo ? open.no : trip.roundNo + 1;
      final round = Round.start(id: ids.newId(), no: no, stopId: trip.currentStopId, entryIds: queue);
      await study.saveTrip(trip.copyWith(roundNo: no));
      await study.saveRound(round);
      // 우선 카드는 한 번 회차에 들어가면 끝(FR-SRS-04).
      await study.removePriority(queue.where(priority.contains));
      return round;
    });
  }
}
