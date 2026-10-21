import '../../domain/study/round.dart';
import '../../domain/trip/stop.dart';
import '../../domain/trip/trip_progress.dart';
import '../ports/dictionary_repository.dart';
import '../ports/study_repository.dart';
import '../ports/system.dart';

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
}

/// 회차 끝(설계서 5장): 별 계산, 최고 별 저장, 회차 닫기. 정거장은 바꾸지 않는다.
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
      await study.closeRound(round.id, now);
      return FinishResult(
        firstGood: round.firstGood,
        total: total,
        stars: stars,
        stop: stops.byId(round.stopId),
        nextStop: after.nextStop(stops),
        tripComplete: after.isComplete,
        justCompleted: !before.isComplete && after.isComplete,
        trip: after,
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
        final trip = await study.trip() ?? TripProgress.start(round.stopId);
        final no = trip.roundNo + 1;
        final next = Round.start(id: ids.newId(), no: no, stopId: round.stopId, entryIds: round.entryIds);
        await study.saveTrip(trip.copyWith(roundNo: no));
        await study.saveRound(next);
        return next;
      });
}

/// Next flight: 다음 정거장으로(완주 후에는 그대로, 노선도에서 고른다).
final class NextFlight {
  const NextFlight({required this.study, required this.dictionary});

  final StudyRepository study;
  final DictionaryRepository dictionary;

  Future<TripProgress> call() async {
    final stops = await dictionary.stops();
    return study.transaction(() async {
      final trip = await study.trip() ?? TripProgress.start(stops.isEmpty ? '' : stops.ordered.first.id);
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
    final trip = await study.trip() ?? TripProgress.start(stops.isEmpty ? '' : stops.ordered.first.id);
    return RouteMap(
      stops: stops,
      trip: trip,
      cleared: trip.clearedCount(stops),
      starSum: trip.starSum(stops),
      openRound: await study.openRound(),
    );
  }
}
