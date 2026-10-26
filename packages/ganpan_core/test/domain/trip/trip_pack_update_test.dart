import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

final _t0 = DateTime.utc(2026, 10, 21, 9);
final _t1 = _t0.add(const Duration(days: 10));

Stop _s(String id, int order) => Stop(id: id, order: order, regionId: 'r', name: {'en': id});

/// 기존 노선: a(100) b(200) c(300) gyeongbokgung(500) e(600)
final _v1 = StopCatalog(regions: const [], stops: [_s('a', 100), _s('b', 200), _s('c', 300), _s('g', 500), _s('e', 600)]);

/// 팩 픽스처 ①: 중간 삽입(550), 지나온 구간 삽입(250)
final _insert = StopCatalog(
  regions: const [],
  stops: [..._v1.ordered, _s('mid', 550), _s('behind', 250)],
);

/// 팩 픽스처 ②: 뒤쪽 추가
final _append = StopCatalog(regions: const [], stops: [..._v1.ordered, _s('last', 700)]);

/// 팩 픽스처 ③: 현재 정거장(g) 삭제
final _removeG = StopCatalog(regions: const [], stops: [_s('a', 100), _s('b', 200), _s('c', 300), _s('e', 600)]);

TripProgress _at(String current, List<String> cleared, {DateTime? completedAt}) {
  var t = TripProgress.begin(_v1, _t0).copyWith(currentStopId: current);
  for (final id in cleared) {
    t = t.finishRound(stopId: id, stars: 2, now: _t0, catalog: _v1);
  }
  return completedAt == null ? t : t.copyWith(completedAt: completedAt);
}

void main() {
  test('begin: 첫 정거장에서 시작, 모든 정거장 기록(별 0), NEW 없음', () {
    final t = TripProgress.begin(_v1, _t0);
    expect(t.currentStopId, 'a');
    expect(t.records.keys.toSet(), _v1.ids.toSet());
    expect(_v1.ordered.where((s) => t.isNew(s.id)), isEmpty);
    expect(t.reachedStopIds, {'a'});
  });

  test('AC-54: 현재 경복궁(500)에 550 정거장이 생기면 다음 비행이 그곳, 별·현재 그대로', () {
    final r = _at('g', ['a', 'b', 'c', 'g']).reconcile(previous: _v1, next: _insert, now: _t1);
    expect(r.newStops, containsAll(['mid', 'behind']));
    expect(r.movedCurrent, isFalse);
    expect(r.trip.currentStopId, 'g');
    expect(r.trip.records['g']!.bestStars, 2);
    expect(r.trip.nextStop(_insert)!.id, 'mid');
  });

  test('AC-55: 지나온 구간(250)에 생긴 정거장은 NEW, 마지막까지 간 다음 목적지', () {
    var t = _at('g', ['a', 'b', 'c', 'g']).reconcile(previous: _v1, next: _insert, now: _t1).trip;
    expect(t.isNew('behind'), isTrue);
    expect(t.stateOf('behind'), StopState.locked);
    t = t.copyWith(currentStopId: 'e');
    for (final id in ['mid', 'e']) {
      t = t.finishRound(stopId: id, stars: 1, now: _t1, catalog: _insert);
    }
    expect(t.nextStop(_insert)!.id, 'behind');
    t = t.copyWith(currentStopId: 'behind').finishRound(stopId: 'behind', stars: 1, now: _t1, catalog: _insert);
    expect(t.isNew('behind'), isFalse); // 한 번 들르면 NEW가 사라진다
  });

  test('AC-55: 완주 후 추가되면 완주 유지, 자유 여행 기본 목적지 = 새 정거장', () {
    final done = _at('e', ['a', 'b', 'c', 'g', 'e']);
    expect(done.isComplete, isTrue);
    final r = done.reconcile(previous: _v1, next: _append, now: _t1);
    expect(r.trip.isComplete, isTrue);
    expect(r.trip.freeTravelDefault(_append), 'last');
    expect(r.trip.stateOf('last'), StopState.open);
  });

  test('AC-56: 현재 정거장이 빠지면 예전 order 기준 다음 정거장으로, 별은 보관하되 집계 제외', () {
    final r = _at('g', ['a', 'b', 'g']).reconcile(previous: _v1, next: _removeG, now: _t1);
    expect(r.movedCurrent, isTrue);
    expect(r.trip.currentStopId, 'e');
    expect(r.trip.records['g']!.bestStars, 2); // 지우지 않는다
    expect(r.trip.clearedCount(_removeG), 2);
  });

  test('현재 정거장이 마지막이었고 빠지면 첫 정거장으로', () {
    final r = _at('e', ['a']).reconcile(
      previous: _v1,
      next: StopCatalog(regions: const [], stops: [_s('a', 100), _s('b', 200)]),
      now: _t1,
    );
    expect(r.trip.currentStopId, 'a');
  });

  test('AC-57: 순번이 바뀌어도 별은 id에 붙어 있다', () {
    final t = _at('c', ['a', 'b']).reconcile(previous: _v1, next: _insert, now: _t1).trip;
    expect(_insert.displayNo('behind'), 3); // 250이 끼어 c는 3번째 → 4번째로 밀린다
    expect(_insert.displayNo('c'), 4);
    expect(t.records['b']!.bestStars, 2);
    expect(t.records['behind']!.bestStars, 0);
  });

  group('chooseStop (자유 여행, FR-ROUTE-08)', () {
    test('완주 전: 안 간 정거장은 거부', () {
      expect(() => _at('b', ['a']).chooseStop('e', _v1), throwsStateError);
    });

    test('완주 전: 별 받은 정거장은 다시 갈 수 있고, 다시 한 뒤 다음 정거장은 원래 가던 곳', () {
      final t = _at('g', ['a', 'b', 'c']).chooseStop('a', _v1);
      expect(t.currentStopId, 'a');
      expect(t.revisiting, isTrue);
      expect(t.records['a']!.bestStars, 2);
      expect(t.stateOf('g', catalog: _v1), StopState.open, reason: '가던 곳으로 돌아갈 수 있다');
      expect(t.stateOf('e', catalog: _v1), StopState.locked);
      expect(t.canChoose('g', _v1), isTrue);
      expect(t.canChoose('e', _v1), isFalse);
      expect(t.nextStop(_v1)!.id, 'g');
      expect(t.chooseStop('g', _v1).revisiting, isFalse);
    });

    test('완주 후에는 아무 정거장이나, 별은 그대로 (AC-48)', () {
      final done = _at('e', ['a', 'b', 'c', 'g', 'e']);
      final t = done.chooseStop('c', _v1);
      expect(t.currentStopId, 'c');
      expect(t.records['c']!.bestStars, 2);
    });

    test('카탈로그에 없는 id는 거부', () {
      expect(() => _at('e', ['a', 'b', 'c', 'g', 'e']).chooseStop('nope', _v1), throwsArgumentError);
    });
  });
}
