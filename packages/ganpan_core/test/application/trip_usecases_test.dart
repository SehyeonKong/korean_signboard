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
  NextFlight get nextFlight => NextFlight(study: repo, dictionary: dict);
  GetRouteMap get routeMap => GetRouteMap(study: repo, dictionary: dict);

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
    expect(await w.repo.openRound(), isNull);
    expect((await w.repo.trip())!.currentStopId, 'incheon');
    expect((await w.repo.trip())!.records['incheon']!.bestStars, 2);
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
}
