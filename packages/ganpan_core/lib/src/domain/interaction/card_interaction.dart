import '../study/review.dart';

enum Side { front, back }

/// again = 앞면 왼쪽 밀기로 이미 Again을 매겨 뒷면을 보는 중.
enum PreGrade { none, again }

enum SwipeDir { left, right }

enum CardEvent { tap, swipeRight, swipeLeft, tapGood, tapAgain }

enum Stamp { gotIt, again, next }

final class CardFace {
  const CardFace({required this.side, required this.preGraded});

  static const initial = CardFace(side: Side.front, preGraded: PreGrade.none);

  final Side side;
  final PreGrade preGraded;

  CardFace flipped() => CardFace(side: side == Side.front ? Side.back : Side.front, preGraded: preGraded);

  @override
  bool operator ==(Object other) => other is CardFace && other.side == side && other.preGraded == preGraded;

  @override
  int get hashCode => Object.hash(side, preGraded);

  @override
  String toString() => '${side.name}, ${preGraded.name}';
}

/// 위젯이 애니메이션으로 실행할 효과.
sealed class Effect {
  const Effect();
}

final class Flip extends Effect {
  const Flip();

  @override
  bool operator ==(Object other) => other is Flip;

  @override
  int get hashCode => (Flip).hashCode;
}

final class SpringBack extends Effect {
  const SpringBack();

  @override
  bool operator ==(Object other) => other is SpringBack;

  @override
  int get hashCode => (SpringBack).hashCode;
}

final class Grade extends Effect {
  const Grade(this.rating);

  final Rating rating;

  @override
  bool operator ==(Object other) => other is Grade && other.rating == rating;

  @override
  int get hashCode => rating.hashCode;
}

final class Dismiss extends Effect {
  const Dismiss(this.dir);

  final SwipeDir dir;

  @override
  bool operator ==(Object other) => other is Dismiss && other.dir == dir;

  @override
  int get hashCode => dir.hashCode;
}

final class InteractionResult {
  const InteractionResult(this.effects, {this.next});

  final List<Effect> effects;

  /// 같은 카드의 다음 상태. null이면 카드가 넘어간다(다음 카드).
  final CardFace? next;

  @override
  bool operator ==(Object other) =>
      other is InteractionResult &&
      other.next == next &&
      other.effects.length == effects.length &&
      [for (var i = 0; i < effects.length; i++) other.effects[i] == effects[i]].every((x) => x);

  @override
  int get hashCode => Object.hash(next, Object.hashAll(effects));

  @override
  String toString() => 'InteractionResult($effects, next: $next)';
}

/// 스와이프 카드 상호작용 리듀서(설계서 3.4). 세로 드래그는 이벤트를 만들지 않는다(위젯 몫).
abstract final class CardInteraction {
  static InteractionResult reduce(CardFace s, CardEvent e) {
    if (e == CardEvent.tap) return InteractionResult(const [Flip()], next: s.flipped());

    final dir = e == CardEvent.swipeRight || e == CardEvent.tapGood ? SwipeDir.right : SwipeDir.left;
    if (s.preGraded == PreGrade.again) return InteractionResult([Dismiss(dir)]); // 채점 없음

    if (dir == SwipeDir.right) return const InteractionResult([Grade(Rating.good), Dismiss(SwipeDir.right)]);
    if (s.side == Side.front) {
      // 앞면에서 왼쪽: 넘기지 않고 뒤집어 정답을 보여준다(FR-SWIPE-09)
      return const InteractionResult(
        [Grade(Rating.again), SpringBack(), Flip()],
        next: CardFace(side: Side.back, preGraded: PreGrade.again),
      );
    }
    return const InteractionResult([Grade(Rating.again), Dismiss(SwipeDir.left)]);
  }

  /// 드래그 중 카드 위 도장.
  static Stamp stampFor(CardFace s, SwipeDir dir) {
    if (s.preGraded == PreGrade.again) return Stamp.next;
    return dir == SwipeDir.right ? Stamp.gotIt : Stamp.again;
  }
}
