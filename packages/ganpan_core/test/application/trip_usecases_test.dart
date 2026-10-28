import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

import '../builders/builders.dart';
import '../fakes/fakes.dart';

final _t0 = DateTime.utc(2026, 10, 21, 9);

final _stops = StopCatalog(regions: const [], stops: [
  for (final (i, id) in ['incheon', 'myeongdong', 'busan'].indexed)
    Stop(id: id, order: (i + 1) * 100, regionId: 'r', name: {'en': id}),
]);

final class _World {
  _World(int n)
      : dict = InMemoryDictionary(
          entries: [for (var i = 0; i < n; i++) SignEntryBuilder().id('g$i').build()],
          stops: _stops,
        );

  final repo = InMemoryStudyRepository();
  final InMemoryDictionary dict;
  final clock = MutableClock(_t0);
  final ids = SeqIdGenerator();

  StartRound get start => StartRound(
      study: repo, dictionary: dict, settings: InMemorySettingsRepository(), clock: clock, ids: ids);
  GradeCard get grade => GradeCard(
      study: repo, scheduler: FixedIntervalScheduler(), clock: clock, ids: ids, random: ScriptedRandom([0, 0, 0]));
  FinishRound get finish => FinishRound(study: repo, dictionary: dict, clock: clock);
  RetryRound get retry => RetryRound(study: repo, clock: clock, ids: ids);
  NextFlight get nextFlight => NextFlight(study: repo, dictionary: dict, clock: clock);
  GetRouteMap get routeMap => GetRouteMap(study: repo, dictionary: dict);
  ChooseStop get choose => ChooseStop(study: repo, dictionary: dict, clock: clock);
  ReconcileTrip get reconcile => ReconcileTrip(study: repo, dictionary: dict, clock: clock);

  /// 회차를 끝까지 채점한다. againAt에 해당하는 순번은 처음에 again.
  Future<Round> play(Round r, {Set<int> againAt = const {}}) async {
    var i = 0;
    while (!r.isFinished) {
      final first = !r.firstPass.containsKey(r.current);
      r = (await grade(r, first && againAt.contains(i) ? Rating.again : Rating.good)).round;
      if (first) i++;
    }
    return r;
  }
}

void main() {
  test('FinishRound: 별·처음 맞힌 수·다음 정거장, 회차 닫기, 정거장은 그대로', () async {
    final w = _World(12);
    final r = await w.play((await w.start())!, againAt: {0, 1});
    final out = await w.finish(r);
    expect((out.firstGood, out.total, out.stars), (8, 10, 2));
    expect(out.stop!.id, 'incheon');
    expect(out.nextStop!.id, 'myeongdong');
    expect(out.tripComplete, isFalse);
    // 회차는 Retry·Next flight 때 닫는다(QA M1)
    expect((await w.repo.openRound())!.id, r.id);
    await w.nextFlight();
    expect(await w.repo.openRound(), isNull);
    expect((await w.repo.trip())!.records['incheon']!.bestStars, 2);
  });

  test('FinishRound: 10장이 안 되는 회차는 10장 기준으로 별을 준다(1/1 → ★, H1)', () async {
    final w = _World(1);
    final r = await w.play((await w.start())!);
    final out = await w.finish(r);
    expect((out.firstGood, out.total, out.stars), (1, 1, 1));
  });

  test('채점 없이 버린 회차는 번호를 차지하지 않는다: Retry → 다른 정거장 고르기 → 새 회차 = 02 (QA M2)', () async {
    final w = _World(30);
    final r = await w.play((await w.start())!);
    await w.finish(r);
    await w.nextFlight();
    final r2 = await w.play((await w.start())!);
    await w.finish(r2);
    final again = await w.retry(r2); // 03, 한 장도 안 봄
    expect(again.no, 3);
    expect(await w.choose('incheon'), isA<StopChosen>());
    final next = (await w.start())!;
    expect(next.no, 3);
  });

  test('RetryRound: 같은 10장, 정거장 그대로, 회차 번호 +1 (AC-47)', () async {
    final w = _World(12);
    final r = await w.play((await w.start())!);
    await w.finish(r);
    final again = await w.retry(r);
    expect(again.entryIds, r.entryIds);
    expect(again.stopId, 'incheon');
    expect(again.no, r.no + 1);
    expect((await w.repo.openRound())!.id, again.id);
  });

  test('NextFlight: 다음 정거장이 현재가 된다 (AC-47)', () async {
    final w = _World(12);
    await w.finish(await w.play((await w.start())!));
    final t = await w.nextFlight();
    expect(t.currentStopId, 'myeongdong');
    expect((await w.repo.trip())!.currentStopId, 'myeongdong');
  });

  test('마지막 정거장까지 별이 생기면 완주(AC-48)', () async {
    final w = _World(40);
    FinishResult? last;
    for (var i = 0; i < 3; i++) {
      last = await w.finish(await w.play((await w.start())!));
      if (i < 2) await w.nextFlight();
    }
    expect(last!.tripComplete, isTrue);
    expect(last.justCompleted, isTrue);
    expect(last.nextStop, isNull);
    expect((await w.nextFlight()).currentStopId, 'busan'); // 완주 후엔 그대로
  });

  test('GetRouteMap: 정거장 목록·현재·집계·열린 회차', () async {
    final w = _World(12);
    await w.finish(await w.play((await w.start())!));
    await w.nextFlight();
    final open = await w.start();
    final m = await w.routeMap();
    expect(m.stops.ordered.map((s) => s.id), ['incheon', 'myeongdong', 'busan']);
    expect(m.trip.currentStopId, 'myeongdong');
    expect((m.cleared, m.starSum, m.total), (1, 3, 3));
    expect(m.openRound!.id, open!.id);
  });

  Future<void> completeTrip(_World w) async {
    for (var i = 0; i < 3; i++) {
      await w.finish(await w.play((await w.start())!));
      if (i < 2) await w.nextFlight();
    }
  }

  group('ChooseStop', () {
    test('완주 전: 안 간 정거장은 거부', () async {
      final w = _World(40);
      await w.start();
      expect(await w.choose('busan'), isA<ChooseRejected>());
    });

    test('완주 전: 별 받은 정거장은 회차 도중에도 다시 간다(하던 회차는 닫힘), 본 카드로 회차를 만든다', () async {
      final w = _World(40);
      await w.finish(await w.play((await w.start())!));
      await w.nextFlight();
      final open = (await w.start())!;
      await w.grade(open, Rating.good);
      expect(await w.choose('incheon'), isA<StopChosen>());
      expect((await w.repo.openRound())?.id, isNot(open.id));
      final again = (await w.start())!;
      expect(again.stopId, 'incheon');
      expect(again.entryIds, isNotEmpty);
    });

    test('완주 후: 정거장을 바꾸고, 다음 회차가 그 정거장으로 시작 (AC-48)', () async {
      final w = _World(40);
      await completeTrip(w);
      final r = await w.choose('incheon');
      expect(r, isA<StopChosen>());
      expect((await w.repo.trip())!.currentStopId, 'incheon');
      expect((await w.start())!.stopId, 'incheon');
    });

    test('열린 회차는 채점 여부와 상관없이 닫고 바꾼다', () async {
      final w = _World(40);
      await completeTrip(w);
      final open = (await w.start())!;
      expect(await w.choose('myeongdong'), isA<StopChosen>()); // 채점 전
      expect((await w.repo.openRound())?.id, isNot(open.id));
      final r2 = (await w.start())!;
      await w.grade(r2, Rating.good);
      expect(await w.choose('incheon'), isA<StopChosen>());
      expect((await w.repo.openRound())?.id, isNot(r2.id));
    });
  });

  test('ReconcileTrip: 새 정거장 기록·현재 정거장 이동을 저장한다', () async {
    final w = _World(12);
    await w.start(); // 여행 시작(incheon)
    final previous = _stops;
    w.dict.replace(
      stops: StopCatalog(regions: const [], stops: [
        const Stop(id: 'myeongdong', order: 200, regionId: 'r', name: {'en': 'm'}),
        const Stop(id: 'busan', order: 300, regionId: 'r', name: {'en': 'b'}),
        const Stop(id: 'jeju', order: 400, regionId: 'r', name: {'en': 'j'}),
      ]),
    );
    w.clock.advance(const Duration(days: 1));
    final r = await w.reconcile(previous: previous);
    expect(r.newStops, ['jeju']);
    expect(r.movedCurrent, isTrue);
    final t = (await w.repo.trip())!;
    expect(t.currentStopId, 'myeongdong');
    expect(t.isNew('jeju'), isTrue);
  });
}
