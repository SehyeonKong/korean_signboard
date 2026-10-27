import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/l10n/app_localizations.dart';
import 'package:ganpan/ui/learn/widgets/swipe_card_stack.dart';

/// 카드 300×400. 30% = 90px.
class _Harness extends StatefulWidget {
  const _Harness({required this.log, this.controller});

  final List<String> log;
  final SwipeCardController? controller;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  final ids = ['a', 'b', 'c'];
  int i = 0;
  int key = 0;
  bool star = false;

  @override
  Widget build(BuildContext context) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Center(
          child: SizedBox(
            width: 300,
            height: 400,
            child: SwipeCardStack(
              cardKey: key,
              entryId: ids[i],
              behindIds: ids.skip(i + 1).toList(),
              controller: widget.controller,
              builder: (context, id, side) => ColoredBox(
                color: Colors.white,
                child: Stack(children: [
                  Center(child: Text('$id ${side.name}')),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => star = !star),
                      child: SizedBox(width: 48, height: 48, child: Icon(star ? Icons.star : Icons.star_border)),
                    ),
                  ),
                ]),
              ),
              onGrade: (r, face) => widget.log.add('grade ${r.name} from ${face.side.name}'),
              onDismissed: (dir) {
                widget.log.add('dismiss ${dir.name}');
                setState(() {
                  i++;
                  key++;
                });
              },
            ),
          ),
        ),
      );
}

Finder get _card => find.byKey(const ValueKey('swipe-card'));

void main() {
  testWidgets('29% 끌면 원위치, 채점 없음', (t) async {
    final log = <String>[];
    await t.pumpWidget(_Harness(log: log));
    await t.drag(_card, const Offset(87, 0));
    await t.pumpAndSettle();
    expect(log, isEmpty);
    expect(find.text('a front'), findsOneWidget);
  });

  testWidgets('31% 끌면 Good 1건 후 다음 카드 (AC-06)', (t) async {
    final log = <String>[];
    await t.pumpWidget(_Harness(log: log));
    await t.drag(_card, const Offset(93, 0));
    await t.pumpAndSettle();
    expect(log, ['grade good from front', 'dismiss right']);
    expect(find.text('b front'), findsWidgets);
  });

  testWidgets('짧아도 빠르게 튕기면(800dp/s 이상) 넘어간다', (t) async {
    final log = <String>[];
    await t.pumpWidget(_Harness(log: log));
    await t.fling(_card, const Offset(60, 0), 1200); // 60px < 30%(90px)
    await t.pumpAndSettle();
    expect(log, ['grade good from front', 'dismiss right']);
  });

  testWidgets('앞면에서 왼쪽 → 넘기지 않고 뒷면으로, Again 1건. 이어서 오른쪽은 채점 없이 넘김 (AC-05)', (t) async {
    final log = <String>[];
    await t.pumpWidget(_Harness(log: log));
    await t.drag(_card, const Offset(-100, 0));
    await t.pumpAndSettle();
    expect(log, ['grade again from front']);
    expect(find.text('a back'), findsOneWidget);

    await t.drag(_card, const Offset(100, 0));
    await t.pumpAndSettle();
    expect(log, ['grade again from front', 'dismiss right']);
  });

  testWidgets('탭하면 뒤집히고, 다시 탭하면 앞면', (t) async {
    final log = <String>[];
    await t.pumpWidget(_Harness(log: log));
    await t.tap(find.text('a front'));
    await t.pumpAndSettle();
    expect(find.text('a back'), findsOneWidget);
    await t.tap(find.text('a back'));
    await t.pumpAndSettle();
    expect(find.text('a front'), findsOneWidget);
    expect(log, isEmpty);
  });

  testWidgets('뒷면에서 왼쪽 → Again 후 넘김', (t) async {
    final log = <String>[];
    await t.pumpWidget(_Harness(log: log));
    await t.tap(_card);
    await t.pumpAndSettle();
    await t.drag(_card, const Offset(-100, 0));
    await t.pumpAndSettle();
    expect(log, ['grade again from back', 'dismiss left']);
  });

  testWidgets('위로 끌면 채점되지 않고 원위치 (AC-10)', (t) async {
    final log = <String>[];
    await t.pumpWidget(_Harness(log: log));
    await t.drag(_card, const Offset(0, -300));
    await t.pumpAndSettle();
    expect(log, isEmpty);
    expect(find.text('a front'), findsOneWidget);
  });

  testWidgets('☆를 탭해도 카드는 뒤집히지 않는다 (AC-09)', (t) async {
    final log = <String>[];
    await t.pumpWidget(_Harness(log: log));
    await t.tap(find.byIcon(Icons.star_border).last); // 앞 카드(뒤 카드도 별이 있음)
    await t.pumpAndSettle();
    expect(find.text('a front'), findsOneWidget);
    expect(find.byIcon(Icons.star), findsWidgets);
  });

  testWidgets('버튼(컨트롤러): Got it·Again도 같은 리듀서 경로', (t) async {
    final log = <String>[];
    final ctrl = SwipeCardController();
    await t.pumpWidget(_Harness(log: log, controller: ctrl));
    ctrl.tapAgain();
    await t.pumpAndSettle();
    expect(find.text('a back'), findsOneWidget);
    ctrl.tapGood();
    await t.pumpAndSettle();
    ctrl.tapGood();
    await t.pumpAndSettle();
    expect(log, ['grade again from front', 'dismiss right', 'grade good from front', 'dismiss right']);
  });

  testWidgets('드래그 중 도장: 오른쪽 GOT IT, 왼쪽 AGAIN', (t) async {
    await t.pumpWidget(_Harness(log: []));
    final g = await t.startGesture(t.getCenter(_card));
    await g.moveBy(const Offset(60, 0));
    await t.pump();
    expect(find.text('GOT IT ✓'), findsOneWidget);
    await g.moveBy(const Offset(-120, 0));
    await t.pump();
    expect(find.text('AGAIN ✕'), findsOneWidget);
    await g.up();
    await t.pumpAndSettle();
  });
}
