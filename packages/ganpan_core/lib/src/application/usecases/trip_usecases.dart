import '../../domain/study/round.dart';
import '../../domain/trip/stop.dart';
import '../../domain/trip/trip_progress.dart';
import '../ports/dictionary_repository.dart';
import '../ports/study_repository.dart';
import '../ports/system.dart';

/// 저장 전 여행을 화면용으로 만들 때 쓰는 기준 시각(모든 정거장이 같은 시각 → NEW 없음).
final _epoch = DateTime.utc(1970);

final class FinishResult {
  const FinishResult({
    required this.firstGood,
    required this.total,
    required this.stars,
    required this.stop,
    required this.nextStop,
    required this.tripComplete,
    required this.justCompleted,
    required this.trip,
    required this.starSum,
    required this.stopCount,
  });

  final int firstGood;
  final int total;
  final int stars;

  /// 이번 회차 정거장(팩에서 빠졌으면 null).
  final Stop? stop;

  /// 다음 정거장 미리보기. 완주했으면 null.
  final Stop? nextStop;
  final bool tripComplete;

  /// 이 회차로 처음 완주했다(도착 화면 "Trip complete").
  final bool justCompleted;
  final TripProgress trip;

  /// 카탈로그 기준 별 합계와 정거장 수("All 40 stops · ★ 87").
  final int starSum;
  final int stopCount;
}

/// 회차 끝(설계서 5장): 별 계산, 최고 별 저장. 정거장은 바꾸지 않는다.
/// 회차는 Retry·Next flight를 고를 때 닫는다(그 전에 앱이 내려가도 다시 열면 도착 화면, QA M1).
final class FinishRound {
  const FinishRound({required this.study, required this.dictionary, required this.clock});

  final StudyRepository study;
  final DictionaryRepository dictionary;
  final Clock clock;

  Future<FinishResult> call(Round round) async {
    final now = clock.now();
    final stops = await dictionary.stops();
    final total = round.entryIds.length;
    final stars = StarRule.of(round.firstGood, total);
    return study.transaction(() async {
      final before = await study.trip() ?? TripProgress.start(round.stopId);
      final after = before.finishRound(stopId: round.stopId, stars: stars, now: now, catalog: stops);
      await study.saveTrip(after);
      return FinishResult(
        firstGood: round.firstGood,
        total: total,
        stars: stars,
        stop: stops.byId(round.stopId),
        nextStop: after.nextStop(stops),
        tripComplete: after.isComplete,
        justCompleted: !before.isComplete && after.isComplete,
        trip: after,
        starSum: after.starSum(stops),
        stopCount: stops.ordered.length,
      );
    });
  }
}

/// Retry: 같은 카드로 새 회차(정거장 그대로, 번호 +1). PRD FR-ROUTE-05.
final class RetryRound {
  const RetryRound({required this.study, required this.clock, required this.ids});

  final StudyRepository study;
  final Clock clock;
  final IdGenerator ids;

  Future<Round> call(Round round) => study.transaction(() async {
        await study.closeRound(round.id, clock.now());
        final trip = await study.trip() ?? TripProgress.start(round.stopId);
        final no = trip.roundNo + 1;
        final next = Round.start(id: ids.newId(), no: no, stopId: round.stopId, entryIds: round.entryIds);
        await study.saveTrip(trip.copyWith(roundNo: no));
        await study.saveRound(next);
        return next;
      });
}

/// Next flight: 다음 정거장으로(완주 후에는 그대로, 노선도에서 고른다). 끝난 회차를 닫는다.
final class NextFlight {
  const NextFlight({required this.study, required this.dictionary, required this.clock});

  final StudyRepository study;
  final DictionaryRepository dictionary;
  final Clock clock;

  Future<TripProgress> call() async {
    final stops = await dictionary.stops();
    return study.transaction(() async {
      final open = await study.openRound();
      if (open != null && open.isFinished) await study.closeRound(open.id, clock.now());
      final trip = await study.trip() ?? TripProgress.begin(stops, _epoch);
      final next = trip.nextFlight(stops);
      await study.saveTrip(next);
      return next;
    });
  }
}

final class RouteMap {
  const RouteMap({
    required this.stops,
    required this.trip,
    required this.cleared,
    required this.starSum,
    required this.openRound,
  });

  final StopCatalog stops;
  final TripProgress trip;
  final int cleared;
  final int starSum;
  final Round? openRound;

  int get total => stops.ordered.length;
}

/// 노선도 화면용(설계서 5장).
final class GetRouteMap {
  const GetRouteMap({required this.study, required this.dictionary});

  final StudyRepository study;
  final DictionaryRepository dictionary;

  Future<RouteMap> call() async {
    final stops = await dictionary.stops();
    final trip = await study.trip() ?? TripProgress.begin(stops, _epoch);
    return RouteMap(
      stops: stops,
      trip: trip,
      cleared: trip.clearedCount(stops),
      starSum: trip.starSum(stops),
      openRound: await study.openRound(),
    );
  }
}

sealed class ChooseStopResult {
  const ChooseStopResult();
}

final class StopChosen extends ChooseStopResult {
  const StopChosen(this.trip);

  final TripProgress trip;
}

/// 완주 전이거나, 채점을 시작한 회차가 있거나, 없는 정거장.
final class ChooseRejected extends ChooseStopResult {
  const ChooseRejected(this.reason);

  final String reason;
}

/// 자유 여행에서 정거장 고르기(FR-ROUTE-08). 채점 전 회차는 버리고, 채점 중인 회차가 있으면 거부.
final class ChooseStop {
  const ChooseStop({required this.study, required this.dictionary, required this.clock});

  final StudyRepository study;
  final DictionaryRepository dictionary;
  final Clock clock;

  Future<ChooseStopResult> call(String stopId) async {
    final stops = await dictionary.stops();
    return study.transaction(() async {
      final trip = await study.trip();
      if (trip == null) return const ChooseRejected('여행 전');
      if (stops.byId(stopId) == null) return const ChooseRejected('없는 정거장');
      if (!trip.canChoose(stopId, stops)) return const ChooseRejected('아직 가지 않은 정거장');
      // 하던 회차는 닫는다. 채점한 카드의 복습 기록은 남고 그 회차의 별만 없다.
      // 한 장도 채점하지 않은 회차였으면 그 번호를 다음 회차가 다시 쓴다(QA M2).
      final open = await study.openRound();
      if (open != null) await study.closeRound(open.id, clock.now());
      final unused = open != null && open.firstPass.isEmpty && trip.roundNo == open.no;
      final next = (unused ? trip.copyWith(roundNo: open.no - 1) : trip).chooseStop(stopId, stops);
      await study.saveTrip(next);
      return StopChosen(next);
    });
  }
}

/// 팩 교체 직후 한 번(설계서 3.10). [previous]는 교체 전 정거장 목록.
final class ReconcileTrip {
  const ReconcileTrip({required this.study, required this.dictionary, required this.clock});

  final StudyRepository study;
  final DictionaryRepository dictionary;
  final Clock clock;

  Future<ReconcileResult> call({required StopCatalog previous}) async {
    final next = await dictionary.stops();
    return study.transaction(() async {
      final trip = await study.trip() ?? TripProgress.begin(previous, _epoch);
      final r = trip.reconcile(previous: previous, next: next, now: clock.now());
      await study.saveTrip(r.trip);
      return r;
    });
  }
}
