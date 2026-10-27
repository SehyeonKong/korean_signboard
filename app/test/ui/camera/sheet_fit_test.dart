import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/ui/learn/widgets/card_faces.dart';

import '../../support/fonts.dart';
import '../../support/test_app.dart';

Finder _tab(String label) => find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Future<void> _settle(WidgetTester t) async {
  await settleApp(t);
  await t.pump(const Duration(milliseconds: 400));
}

/// QA M7: 간판 상세 시트에서 카드가 고정 높이로 잘리지 않는다. 시트 전체가 한 번에 스크롤되어
/// 예문·재생 버튼까지 내려 볼 수 있다(카드 안 따로 스크롤 없음).
void main() {
  setUpAll(loadTestFonts);

  testWidgets('덱 카드 상세: 카드 안 스크롤 없이 시트 스크롤로 예문 재생까지', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.1;
    t.view.physicalSize = const Size(1080, 2220);
    t.view.devicePixelRatio = 2.75;
    addTearDown(() {
      t.platformDispatcher.clearTextScaleFactorTestValue();
      t.view.reset();
    });
    await t.pumpWidget(testApp(overrides: testOverrides(only: ['yakguk', 'bunsik', 'chigwa'])));
    await _settle(t);
    await t.tap(_tab('DECK'));
    await _settle(t);
    await t.tap(find.byKey(const ValueKey('deck-cell-yakguk')));
    await _settle(t);
    await _settle(t);
    final inner = find.descendant(of: find.byType(VisaBack), matching: find.byType(Scrollable));
    if (inner.evaluate().isNotEmpty) {
      expect(t.state<ScrollableState>(inner.first).position.maxScrollExtent, 0, reason: '카드 안이 따로 스크롤된다');
    }
    final play = find.bySemanticsLabel('Play sentence');
    await t.scrollUntilVisible(play, 120, scrollable: find.descendant(of: find.byType(BottomSheet), matching: find.byType(Scrollable)).first);
    expect(t.getRect(play).bottom, lessThanOrEqualTo(t.view.physicalSize.height / t.view.devicePixelRatio));
  });
}
