import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

/// ReviewScheduler 계약(설계서 6.4). 가짜와 앱 어댑터(FSRS)가 모두 통과해야 한다.
void reviewSchedulerContract(String name, ReviewScheduler Function() create) {
  group('ReviewScheduler 계약: $name', () {
    final t0 = DateTime.utc(2026, 10, 21, 9);
    late ReviewScheduler s;
    setUp(() => s = create());

    ReviewLog log(int i, Rating r, DateTime at, {bool undone = false}) =>
        ReviewLog(id: 'log-$i', entryId: 'bunsik', rating: r, reviewedAt: at, roundId: 'r1', undone: undone);

    /// 매번 due 시각에 채점한다.
    List<ReviewState> run(List<Rating> ratings) {
      var st = s.initial('bunsik', t0);
      final out = <ReviewState>[];
      for (final r in ratings) {
        st = s.next(st, r, st.due.isBefore(t0) ? t0 : st.due);
        out.add(st);
      }
      return out;
    }

    test('initial: fresh, 바로 만기, reps·lapses 0', () {
      final st = s.initial('bunsik', t0);
      expect(st.entryId, 'bunsik');
      expect(st.phase, SrsPhase.fresh);
      expect(st.due, t0);
      expect((st.reps, st.lapses), (0, 0));
      expect(st.lastReview, isNull);
    });

    test('첫 good: fresh를 벗어나고 reps 1, lastReview 기록', () {
      final st = s.next(s.initial('bunsik', t0), Rating.good, t0);
      expect(st.phase, isNot(SrsPhase.fresh));
      expect(st.reps, 1);
      expect(st.lastReview, t0);
      expect(st.due.isAfter(t0), isTrue);
    });

    test('good을 연속으로 받으면 간격이 늘어난다', () {
      final states = run(List.filled(6, Rating.good));
      final gaps = [
        for (final st in states) st.due.difference(st.lastReview!),
      ];
      for (var i = 1; i < gaps.length; i++) {
        expect(gaps[i] >= gaps[i - 1], isTrue, reason: '간격 $i: ${gaps[i - 1]} → ${gaps[i]}');
      }
      expect(gaps.last > gaps.first, isTrue);
      expect(states.last.phase, SrsPhase.review);
    });

    test('복습 단계에서 again: 간격이 짧아지고 lapses +1, relearning', () {
      final states = run([...List.filled(5, Rating.good), Rating.again]);
      final before = states[states.length - 2], after = states.last;
      expect(after.due.difference(after.lastReview!) < before.due.difference(before.lastReview!), isTrue);
      expect(after.lapses, before.lapses + 1);
      expect(after.phase, SrsPhase.relearning);
    });

    test('처음 배울 때 again은 lapses를 늘리지 않는다', () {
      final st = s.next(s.initial('bunsik', t0), Rating.again, t0);
      expect(st.lapses, 0);
      expect(st.reps, 1);
    });

    test('replay는 순차 next와 같다', () {
      final ratings = [Rating.good, Rating.again, Rating.good, Rating.good];
      var st = s.initial('bunsik', t0);
      final logs = <ReviewLog>[];
      for (final (i, r) in ratings.indexed) {
        final at = st.due.isBefore(t0) ? t0 : st.due;
        logs.add(log(i, r, at));
        st = s.next(st, r, at);
      }
      expect(s.replay('bunsik', logs, t0), st);
    });

    test('replay는 undone 기록을 건너뛴다', () {
      final t1 = t0.add(const Duration(days: 1));
      final withUndone = s.replay('bunsik', [log(0, Rating.good, t0), log(1, Rating.again, t1, undone: true)], t0);
      final without = s.replay('bunsik', [log(0, Rating.good, t0)], t0);
      expect(withUndone, without);
    });

    test('기록이 없으면 replay = initial', () {
      expect(s.replay('bunsik', const [], t0), s.initial('bunsik', t0));
    });

    test("assumeKnown: '이미 앎' = 복습 단계, 정한 간격 뒤 만기, 다음 good은 간격을 늘린다", () {
      const week = Duration(days: 7);
      final st = s.assumeKnown('bunsik', t0, week);
      expect(st.phase, SrsPhase.review);
      expect(st.due, t0.add(week));
      expect((st.reps, st.lapses), (0, 0));
      final after = s.next(st, Rating.good, st.due);
      expect(after.due.difference(after.lastReview!) > week, isTrue);
    });
  });
}
