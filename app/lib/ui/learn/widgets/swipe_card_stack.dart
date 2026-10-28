import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../../l10n/app_localizations.dart';

/// 카드 한 면을 그린다. [side]에 맞는 면을 돌려준다.
typedef CardFaceBuilder = Widget Function(BuildContext context, String entryId, Side side);

/// 바깥 버튼(Again / Got it)이 카드와 같은 경로로 이벤트를 보내게 한다.
class SwipeCardController {
  _SwipeCardStackState? _state;

  void tapGood() => _state?._send(CardEvent.tapGood);
  void tapAgain() => _state?._send(CardEvent.tapAgain);
  void flip() => _state?._send(CardEvent.tap);

  /// 지금 카드의 면(되돌리기 기록용).
  CardFace? get face => _state?._face;
  bool get busy => _state?._busy ?? true;
}

/// 스와이프 카드 더미(설계서 7.3). 상태 전이는 core [CardInteraction]이 정하고,
/// 이 위젯은 효과(Flip·SpringBack·Grade·Dismiss)를 애니메이션으로 실행한다.
///
/// 카드가 바뀔 때마다 [cardKey]를 바꿔야 한다(같은 카드를 다시 보여줄 때도 새 키).
class SwipeCardStack extends StatefulWidget {
  const SwipeCardStack({
    super.key,
    required this.cardKey,
    required this.entryId,
    this.behindIds = const [],
    this.initialFace = CardFace.initial,
    required this.builder,
    required this.onGrade,
    required this.onDismissed,
    this.controller,
    this.stampBuilder,
    this.onFaceChanged,
  });

  final Object cardKey;
  final String entryId;
  /// 뒤에 쌓아 보일 카드(가까운 순, 최대 2장).
  final List<String> behindIds;
  final CardFace initialFace;
  final CardFaceBuilder builder;

  /// 채점 효과가 나오면 바로 부른다(되돌리기 기록에 쓸 face도 넘긴다).
  final void Function(Rating rating, CardFace faceBefore) onGrade;

  /// 카드가 화면 밖으로 날아간 뒤 부른다. 부모는 다음 카드로 바꾼다.
  final void Function(SwipeDir dir) onDismissed;
  final SwipeCardController? controller;

  /// 같은 카드에서 면이 바뀌었을 때(뒷면 자동 재생 등).
  final void Function(CardFace face)? onFaceChanged;

  /// 도장 모양. 기본은 테두리 글자.
  final Widget Function(BuildContext context, Stamp stamp)? stampBuilder;

  /// 넘김 임계값: 카드 폭의 30% 또는 800 dp/s.
  static const distanceThreshold = 0.3;
  static const velocityThreshold = 800.0;

  @override
  State<SwipeCardStack> createState() => _SwipeCardStackState();
}

class _SwipeCardStackState extends State<SwipeCardStack> with TickerProviderStateMixin {
  late CardFace _face;
  Offset _drag = Offset.zero;
  double _width = 1;
  bool _busy = false;

  late final AnimationController _move = AnimationController.unbounded(vsync: this);
  late final AnimationController _flip = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
  Offset _moveFrom = Offset.zero;
  Offset _moveTo = Offset.zero;

  @override
  void initState() {
    super.initState();
    _reset();
    widget.controller?._state = this;
    _move.addListener(() => setState(() => _drag = Offset.lerp(_moveFrom, _moveTo, _move.value)!));
  }

  void _reset() {
    _face = widget.initialFace;
    _flip.value = _face.side == Side.back ? 1 : 0;
    _drag = Offset.zero;
    _busy = false;
  }

  @override
  void didUpdateWidget(SwipeCardStack old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller?._state = null;
      widget.controller?._state = this;
    }
    if (old.cardKey != widget.cardKey) {
      _move.stop();
      _flip.stop();
      _reset();
    }
  }

  @override
  void dispose() {
    if (widget.controller?._state == this) widget.controller?._state = null;
    _move.dispose();
    _flip.dispose();
    super.dispose();
  }

  double get _progress => (_drag.dx.abs() / (SwipeCardStack.distanceThreshold * _width)).clamp(0.0, 1.0);

  // ---- 제스처 ----

  void _onPanStart(DragStartDetails _) {
    if (_busy) return;
    _move.stop();
  }

  void _onPanUpdate(DragUpdateDetails d) {
    if (_busy) return;
    // 세로는 0.3배 저항으로 따라온다(이벤트는 만들지 않음, FR-SWIPE-12)
    setState(() => _drag += Offset(d.delta.dx, d.delta.dy * 0.3));
  }

  void _onPanEnd(DragEndDetails d) {
    if (_busy) return;
    final vx = d.velocity.pixelsPerSecond.dx;
    final far = _drag.dx.abs() >= SwipeCardStack.distanceThreshold * _width;
    final fast = vx.abs() >= SwipeCardStack.velocityThreshold && vx.sign == _drag.dx.sign && _drag.dx != 0;
    if (far || fast) {
      _send(_drag.dx > 0 ? CardEvent.swipeRight : CardEvent.swipeLeft);
    } else {
      _springBack();
    }
  }

  // ---- 리듀서와 효과 ----

  Future<void> _send(CardEvent e) async {
    if (_busy) return;
    final before = _face;
    final result = CardInteraction.reduce(before, e);
    final running = <Future<void>>[];
    _busy = true;
    for (final effect in result.effects) {
      switch (effect) {
        case Grade(:final rating):
          widget.onGrade(rating, before);
        case Flip():
          running.add(_runFlip());
        case SpringBack():
          running.add(_springBack());
        case Dismiss(:final dir):
          running.add(_flyOut(dir));
      }
    }
    final next = result.next;
    if (next != null && next != _face) {
      _face = next;
      widget.onFaceChanged?.call(next);
    }
    await Future.wait(running);
    if (!mounted) return;
    final dismissed = result.effects.whereType<Dismiss>().firstOrNull;
    if (dismissed != null) {
      widget.onDismissed(dismissed.dir);
    } else {
      setState(() => _busy = false);
    }
  }

  Future<void> _runFlip() {
    setState(() {});
    return _face.side == Side.front ? _flip.forward() : _flip.reverse();
  }

  Future<void> _springBack() async {
    _moveFrom = _drag;
    _moveTo = Offset.zero;
    _move.value = 0;
    const spring = SpringDescription(mass: 1, stiffness: 300, damping: 20);
    await _move.animateWith(SpringSimulation(spring, 0, 1, 0));
    if (mounted) setState(() => _drag = Offset.zero);
  }

  Future<void> _flyOut(SwipeDir dir) async {
    unawaited(HapticFeedback.lightImpact());
    _moveFrom = _drag;
    _moveTo = Offset((dir == SwipeDir.right ? 1.5 : -1.5) * _width, _drag.dy);
    _move.value = 0;
    await _move.animateTo(1, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
  }

  // ---- 그리기 ----

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return LayoutBuilder(builder: (context, c) {
      _width = c.maxWidth;
      final p = _progress;
      final dir = _drag.dx >= 0 ? SwipeDir.right : SwipeDir.left;
      final angle = (_drag.dx / _width).clamp(-1.0, 1.0) * 15 * math.pi / 180;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          // 뒤 카드: 아래 중심으로 depth마다 10px 내려가고 4.5% 작게(프로토타입 peek).
          // 앞 카드를 밀수록 한 칸씩 올라온다.
          for (final (i, id) in widget.behindIds.take(2).toList().indexed.toList().reversed)
            Positioned.fill(
              child: Transform.translate(
                offset: Offset(0, 10 * (i + 1 - p)),
                child: Transform.scale(
                  alignment: Alignment.bottomCenter,
                  scale: 1 - 0.045 * (i + 1 - p),
                  child: IgnorePointer(
                    child: ExcludeSemantics(child: widget.builder(context, id, Side.front)),
                  ),
                ),
              ),
            ),
          Positioned.fill(
            child: Transform.translate(
              offset: _drag,
              child: Transform.rotate(
                angle: angle,
                alignment: Alignment.bottomCenter,
                child: Semantics(
                  customSemanticsActions: {
                    CustomSemanticsAction(label: l.actFlip): () => _send(CardEvent.tap),
                    CustomSemanticsAction(label: l.gotBtn): () => _send(CardEvent.tapGood),
                    CustomSemanticsAction(label: l.againBtn): () => _send(CardEvent.tapAgain),
                  },
                  child: GestureDetector(
                    key: const ValueKey('swipe-card'),
                    behavior: HitTestBehavior.opaque,
                    // 손가락이 움직인 거리 전체로 임계값을 잰다(터치 여유분을 빼지 않음)
                    dragStartBehavior: DragStartBehavior.down,
                    onTap: () => _send(CardEvent.tap),
                    onPanStart: _onPanStart,
                    onPanUpdate: _onPanUpdate,
                    onPanEnd: _onPanEnd,
                    child: Stack(
                      children: [
                        Positioned.fill(child: _flipping(context)),
                        if (p > 0)
                          Positioned(
                            top: 24,
                            left: dir == SwipeDir.right ? 20 : null,
                            right: dir == SwipeDir.left ? 20 : null,
                            child: Opacity(
                              opacity: p,
                              child: Transform.rotate(
                                angle: -15 * math.pi / 180,
                                child: (widget.stampBuilder ?? _defaultStamp)(
                                    context, CardInteraction.stampFor(_face, dir)),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _flipping(BuildContext context) => AnimatedBuilder(
        animation: _flip,
        builder: (context, _) {
          final t = _flip.value;
          final showBack = t > 0.5;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(math.pi * t),
            child: showBack
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: KeyedSubtree(
                        key: const ValueKey('card-back'), child: widget.builder(context, widget.entryId, Side.back)),
                  )
                : KeyedSubtree(
                    key: const ValueKey('card-front'), child: widget.builder(context, widget.entryId, Side.front)),
          );
        },
      );

  static Widget _defaultStamp(BuildContext context, Stamp s) {
    final (text, color) = switch (s) {
      Stamp.gotIt => ('GOT IT ✓', const Color(0xFF0E9F6E)),
      Stamp.again => ('AGAIN ✕', const Color(0xFFE8553A)),
      Stamp.next => ('NEXT →', const Color(0xFF5D6B85)),
    };
    return DecoratedBox(
      decoration: BoxDecoration(border: Border.all(color: color, width: 3), borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 22, letterSpacing: 1)),
      ),
    );
  }
}
