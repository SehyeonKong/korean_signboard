import 'package:test/test.dart';

import 'system_fakes.dart';

void main() {
  group('FixedClock', () {
    test('항상 같은 시각을 돌려준다', () {
      final t = DateTime.utc(2026, 10, 21, 9);
      final clock = FixedClock(t);
      expect(clock.now(), t);
      expect(clock.now(), t);
    });
  });

  group('MutableClock', () {
    test('advance로 시간을 앞으로 옮긴다', () {
      final clock = MutableClock(DateTime.utc(2026, 10, 21));
      clock.advance(const Duration(days: 7));
      expect(clock.now(), DateTime.utc(2026, 10, 28));
    });

    test('set으로 임의 시각을 정한다', () {
      final clock = MutableClock(DateTime.utc(2026, 10, 21));
      clock.set(DateTime.utc(2027, 1, 1));
      expect(clock.now(), DateTime.utc(2027, 1, 1));
    });
  });

  group('SeqIdGenerator', () {
    test('id-1, id-2 … 순서로 만든다', () {
      final ids = SeqIdGenerator();
      expect([ids.newId(), ids.newId(), ids.newId()], ['id-1', 'id-2', 'id-3']);
    });

    test('접두어를 바꿀 수 있다', () {
      expect(SeqIdGenerator(prefix: 'log').newId(), 'log-1');
    });
  });

  group('ScriptedRandom', () {
    test('정해 둔 순서대로 돌려준다', () {
      final r = ScriptedRandom([2, 0, 1]);
      expect([r.nextInt(5), r.nextInt(5), r.nextInt(5)], [2, 0, 1]);
    });

    test('max 이상 값이면 StateError', () {
      final r = ScriptedRandom([3]);
      expect(() => r.nextInt(3), throwsStateError);
    });

    test('다 쓰면 StateError', () {
      final r = ScriptedRandom([0]);
      r.nextInt(1);
      expect(() => r.nextInt(1), throwsStateError);
    });
  });
}
