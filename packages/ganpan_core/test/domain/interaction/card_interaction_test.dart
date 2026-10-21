import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

const _fn = CardFace(side: Side.front, preGraded: PreGrade.none);
const _bn = CardFace(side: Side.back, preGraded: PreGrade.none);
const _ba = CardFace(side: Side.back, preGraded: PreGrade.again);
const _fa = CardFace(side: Side.front, preGraded: PreGrade.again);

void main() {
  InteractionResult r(CardFace s, CardEvent e) => CardInteraction.reduce(s, e);

  group('front, none', () {
    test('tap → flip, back', () {
      expect(r(_fn, CardEvent.tap), const InteractionResult([Flip()], next: _bn));
    });

    for (final e in [CardEvent.swipeRight, CardEvent.tapGood]) {
      test('$e → grade(good), dismiss(right), 다음 카드', () {
        expect(r(_fn, e), const InteractionResult([Grade(Rating.good), Dismiss(SwipeDir.right)]));
      });
    }

    for (final e in [CardEvent.swipeLeft, CardEvent.tapAgain]) {
      test('$e → grade(again), springBack, flip → back, again (AC-05)', () {
        expect(r(_fn, e), const InteractionResult([Grade(Rating.again), SpringBack(), Flip()], next: _ba));
      });
    }
  });

  group('back, none', () {
    test('tap → flip, front', () => expect(r(_bn, CardEvent.tap), const InteractionResult([Flip()], next: _fn)));

    for (final e in [CardEvent.swipeRight, CardEvent.tapGood]) {
      test('$e → grade(good), dismiss(right)', () {
        expect(r(_bn, e), const InteractionResult([Grade(Rating.good), Dismiss(SwipeDir.right)]));
      });
    }

    for (final e in [CardEvent.swipeLeft, CardEvent.tapAgain]) {
      test('$e → grade(again), dismiss(left)', () {
        expect(r(_bn, e), const InteractionResult([Grade(Rating.again), Dismiss(SwipeDir.left)]));
      });
    }
  });

  group('preGraded = again: 채점 없이 넘기기만(AC-05)', () {
    for (final s in [_ba, _fa]) {
      test('${s.side} : 오른쪽·✓ → dismiss(right), 왼쪽·✕ → dismiss(left)', () {
        expect(r(s, CardEvent.swipeRight), const InteractionResult([Dismiss(SwipeDir.right)]));
        expect(r(s, CardEvent.tapGood), const InteractionResult([Dismiss(SwipeDir.right)]));
        expect(r(s, CardEvent.swipeLeft), const InteractionResult([Dismiss(SwipeDir.left)]));
        expect(r(s, CardEvent.tapAgain), const InteractionResult([Dismiss(SwipeDir.left)]));
      });
    }

    test('back, again 에서 tap → front, again', () {
      expect(r(_ba, CardEvent.tap), const InteractionResult([Flip()], next: _fa));
    });

    test('front, again 에서 tap → back, again', () {
      expect(r(_fa, CardEvent.tap), const InteractionResult([Flip()], next: _ba));
    });
  });

  group('드래그 중 도장', () {
    test('preGraded 없음: 오른쪽 GOT IT, 왼쪽 AGAIN', () {
      expect(CardInteraction.stampFor(_fn, SwipeDir.right), Stamp.gotIt);
      expect(CardInteraction.stampFor(_bn, SwipeDir.left), Stamp.again);
    });

    test('preGraded = again이면 방향과 상관없이 NEXT', () {
      expect(CardInteraction.stampFor(_ba, SwipeDir.right), Stamp.next);
      expect(CardInteraction.stampFor(_fa, SwipeDir.left), Stamp.next);
    });
  });

  test('새 카드는 front, none', () => expect(CardFace.initial, _fn));

  group('UndoStack', () {
    test('넣은 역순으로 꺼낸다', () {
      final s = UndoStack<int>()
        ..push(1)
        ..push(2);
      expect(s.pop(), 2);
      expect(s.pop(), 1);
      expect(s.canUndo, isFalse);
    });

    test('20개를 넘으면 가장 오래된 것을 버린다', () {
      final s = UndoStack<int>();
      for (var i = 0; i < 25; i++) {
        s.push(i);
      }
      expect(s.length, 20);
      final popped = <int>[];
      while (s.canUndo) {
        popped.add(s.pop());
      }
      expect(popped.last, 5);
    });

    test('비었을 때 pop은 StateError', () => expect(() => UndoStack<int>().pop(), throwsStateError));

    test('clear', () {
      final s = UndoStack<int>()..push(1);
      s.clear();
      expect(s.canUndo, isFalse);
    });
  });
}
