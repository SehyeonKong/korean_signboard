import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

import '../../fakes/fakes.dart';

Round _round([int n = 10]) =>
    Round.start(id: 'r1', no: 1, stopId: 'incheon', entryIds: [for (var i = 0; i < n; i++) 'c$i']);

void main() {
  test('시작: 큐 = 뽑은 카드, 현재 = 맨 앞, 끝나지 않음', () {
    final r = _round();
    expect(r.current, 'c0');
    expect(r.queue, hasLength(10));
    expect(r.isFinished, isFalse);
    expect(r.canUndo, isFalse);
  });

  test('good: 맨 앞을 빼고 done에 넣는다', () {
    final r = _round().grade(Rating.good, ScriptedRandom([]).nextInt);
    expect(r.current, 'c1');
    expect(r.done, {'c0'});
  });

  test('남은 카드가 8장일 때 again → 3~5장 뒤에 다시 나온다(AC-07)', () {
    final base = _round().grade(Rating.good, ScriptedRandom([]).nextInt); // 남은 9장, 현재 c1
    for (final (pick, pos) in [(0, 3), (1, 4), (2, 5)]) {
      final r = base.grade(Rating.again, ScriptedRandom([pick]).nextInt);
      expect(r.queue.indexOf('c1'), pos, reason: 'random $pick');
      expect(r.queue, hasLength(9));
      expect(r.done, {'c0'});
    }
  });

  test('남은 카드가 적으면 맨 뒤(남은 2장 → 2번 자리, 1장 → 1번, 0장 → 바로 다시)', () {
    for (final (n, pos) in [(3, 2), (2, 1), (1, 0)]) {
      final r = _round(n).grade(Rating.again, ScriptedRandom([2]).nextInt);
      expect(r.queue.indexOf('c0'), pos, reason: '카드 $n장');
      expect(r.queue, hasLength(n));
    }
  });

  test('firstPass는 처음 채점만 기록하고 firstGood을 센다', () {
    var r = _round(3);
    r = r.grade(Rating.again, ScriptedRandom([0]).nextInt); // c0 again → 뒤로
    r = r.grade(Rating.good, ScriptedRandom([]).nextInt); // c1
    r = r.grade(Rating.good, ScriptedRandom([]).nextInt); // c2
    r = r.grade(Rating.good, ScriptedRandom([]).nextInt); // c0 다시 → good
    expect(r.isFinished, isTrue);
    expect(r.firstPass, {'c0': Rating.again, 'c1': Rating.good, 'c2': Rating.good});
    expect(r.firstGood, 2);
  });

  test('undo는 큐·done·firstPass를 채점 전으로 되돌린다', () {
    final before = _round().grade(Rating.good, ScriptedRandom([]).nextInt);
    final after = before.grade(Rating.again, ScriptedRandom([1]).nextInt);
    final back = after.undo();
    expect(back.queue, before.queue);
    expect(back.done, before.done);
    expect(back.firstPass, before.firstPass);
  });

  test('undo는 최대 20번까지', () {
    var r = Round.start(id: 'r', no: 1, stopId: 's', entryIds: [for (var i = 0; i < 25; i++) 'c$i']);
    for (var i = 0; i < 25; i++) {
      r = r.grade(Rating.good, ScriptedRandom([]).nextInt);
    }
    var undos = 0;
    while (r.canUndo) {
      r = r.undo();
      undos++;
    }
    expect(undos, 20);
    expect(r.current, 'c5');
  });

  test('되돌릴 게 없으면 undo는 StateError, 빈 큐에서 grade도 StateError', () {
    expect(() => _round().undo(), throwsStateError);
    expect(() => _round(0).grade(Rating.good, ScriptedRandom([]).nextInt), throwsStateError);
  });

  test('불변: grade는 원래 회차를 바꾸지 않는다', () {
    final r = _round();
    r.grade(Rating.good, ScriptedRandom([]).nextInt);
    expect(r.current, 'c0');
  });
}
