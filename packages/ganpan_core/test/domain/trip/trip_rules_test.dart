import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

final _t0 = DateTime.utc(2026, 10, 21, 9);

StopCatalog _catalog(List<String> ids) => StopCatalog(regions: const [], stops: [
      for (final (i, id) in ids.indexed) Stop(id: id, order: (i + 1) * 100, regionId: 'r', name: {'en': id}),
    ]);

TripProgress _trip(String current, Map<String, int> stars, {DateTime? completedAt}) => TripProgress(
      currentStopId: current,
      roundNo: 5,
      completedAt: completedAt,
      records: {
        for (final MapEntry(:key, :value) in stars.entries)
          key: StopRecord(bestStars: value, firstSeenAt: _t0, clearedAt: value > 0 ? _t0 : null, visitedAt: _t0),
      },
    );

void main() {
  group('StarRule (AC-46)', () {
    test('처음 채점 Good 10/9/8/7 → 별 3/2/2/1', () {
      expect([10, 9, 8, 7].map((g) => StarRule.of(g, 10)), [3, 2, 2, 1]);
    });

    test('10장이 안 되는 회차도 같은 비율(5장: 5 → 3, 4 → 2, 3 → 1)', () {
      expect([5, 4, 3].map((g) => StarRule.of(g, 5)), [3, 2, 1]);
    });

    test('0장 회차는 별 1(빈 회차는 만들지 않지만 경계값)', () => expect(StarRule.of(0, 0), 3));
  });

  group('finishRound', () {
    final cat = _catalog(['a', 'b', 'c']);

    test('최고 별만 저장한다: ★★ 뒤에 ★ → ★★ (AC-46)', () {
      var t = _trip('a', {});
      t = t.finishRound(stopId: 'a', stars: 2, now: _t0, catalog: cat);
      t = t.finishRound(stopId: 'a', stars: 1, now: _t0, catalog: cat);
      expect(t.records['a']!.bestStars, 2);
      expect(t.currentStopId, 'a'); // 정거장은 바꾸지 않는다
    });

    test('처음 깬 시각과 들른 시각을 남긴다', () {
      final later = _t0.add(const Duration(days: 1));
      var t = _trip('a', {}).finishRound(stopId: 'a', stars: 1, now: _t0, catalog: cat);
      t = t.finishRound(stopId: 'a', stars: 3, now: later, catalog: cat);
      expect(t.records['a']!.clearedAt, _t0);
      expect(t.records['a']!.visitedAt, later);
    });

    test('카탈로그의 모든 정거장에 별이 생기면 완주 시각 기록(AC-48)', () {
      var t = _trip('c', {'a': 1, 'b': 2});
      expect(t.isComplete, isFalse);
      t = t.finishRound(stopId: 'c', stars: 1, now: _t0, catalog: cat);
      expect(t.completedAt, _t0);
    });

    test('완주 시각은 처음 한 번만', () {
      final later = _t0.add(const Duration(days: 3));
      final t = _trip('c', {'a': 1, 'b': 1, 'c': 1}, completedAt: _t0)
          .finishRound(stopId: 'c', stars: 3, now: later, catalog: cat);
      expect(t.completedAt, _t0);
    });
  });

  group('nextStop (FR-ROUTE-11)', () {
    final cat = _catalog(['a', 'b', 'c', 'd']);

    test('뒤쪽에서 별 없는 첫 정거장', () {
      expect(_trip('a', {'a': 2}).nextStop(cat)!.id, 'b');
    });

    test('바로 뒤가 이미 별이 있으면 건너뛴다', () {
      expect(_trip('a', {'a': 2, 'b': 1}).nextStop(cat)!.id, 'c');
    });

    test('뒤쪽에 없으면 앞에서부터(지나온 구간에 끼워진 정거장)', () {
      expect(_trip('d', {'a': 1, 'c': 1, 'd': 1}).nextStop(cat)!.id, 'b');
    });

    test('모두 별이 있으면 null(완주)', () {
      expect(_trip('d', {'a': 1, 'b': 1, 'c': 1, 'd': 1}).nextStop(cat), isNull);
    });

    test('완주 후에는 null(사용자가 고른다)', () {
      final cat5 = _catalog(['a', 'b', 'c', 'd', 'e']); // e는 완주 뒤 새로 생긴 정거장
      expect(_trip('d', {'a': 1, 'b': 1, 'c': 1, 'd': 1}, completedAt: _t0).nextStop(cat5), isNull);
    });

    test('현재 정거장도 별이 없으면 그대로 다음은 뒤쪽 기준', () {
      expect(_trip('b', {}).nextStop(cat)!.id, 'c');
    });
  });

  group('nextFlight (AC-47)', () {
    final cat = _catalog(['a', 'b', 'c']);

    test('다음 정거장이 현재가 된다', () {
      expect(_trip('a', {'a': 3}).nextFlight(cat).currentStopId, 'b');
    });

    test('완주했으면 그대로(노선도에서 고른다)', () {
      final t = _trip('c', {'a': 1, 'b': 1, 'c': 1}, completedAt: _t0);
      expect(t.nextFlight(cat).currentStopId, 'c');
    });
  });

  group('노선도 집계는 카탈로그에 있는 정거장만(FR-ROUTE-13)', () {
    test('clearedCount, starSum', () {
      final t = _trip('a', {'a': 3, 'b': 2, 'gone': 3});
      final cat = _catalog(['a', 'b', 'c']);
      expect(t.clearedCount(cat), 2);
      expect(t.starSum(cat), 5);
    });
  });

  group('stateOf (노선도 표시)', () {
    final cat = _catalog(['a', 'b', 'c']);

    test('완주 전: current / cleared / locked', () {
      final t = _trip('b', {'a': 2});
      expect(['a', 'b', 'c'].map((id) => t.stateOf(id)), [StopState.cleared, StopState.current, StopState.locked]);
    });

    test('완주 후: 별 없는 정거장은 open', () {
      final t = _trip('a', {'a': 1, 'b': 1}, completedAt: _t0);
      expect(t.stateOf('c'), StopState.open);
    });
  });
}
