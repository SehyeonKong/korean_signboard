import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/ui/learn/widgets/card_faces.dart';

import '../../support/fonts.dart';
import '../../support/test_app.dart';

/// QA M6: 노트8(글자 1.1)에서 뒷면이 카드보다 길면 아래가 말없이 잘리지 않고, 더 있다는 표시(흐림)가 보인다.
void main() {
  setUpAll(loadTestFonts);
  for (final id in ['suhamul', 'ipgukjang', 'yakguk']) {
    testWidgets('$id 뒷면: 다 들어가거나, 넘치면 아래 흐림 표시', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.1;
      t.view.physicalSize = const Size(1080, 2220);
      t.view.devicePixelRatio = 2.75;
      addTearDown(() {
        t.platformDispatcher.clearTextScaleFactorTestValue();
        t.view.reset();
      });
      await t.pumpWidget(testApp(overrides: testOverrides(only: [id])));
      await settleApp(t);
      await t.tap(find.byKey(const ValueKey('swipe-card')));
      await settleApp(t);
      await t.pump(const Duration(milliseconds: 600));
      final scroll = find.descendant(of: find.byType(VisaBack), matching: find.byType(Scrollable));
      final pos = t.state<ScrollableState>(scroll.first).position;
      final more = find.descendant(of: find.byType(VisaBack), matching: find.byKey(const ValueKey('more-below')));
      expect(more, pos.maxScrollExtent > 0 ? findsOneWidget : findsNothing, reason: '넘친 높이 ${pos.maxScrollExtent}');
      if (pos.maxScrollExtent > 0) {
        // 끝까지 내리면 흐림이 사라진다
        pos.jumpTo(pos.maxScrollExtent);
        await t.pump();
        expect(more, findsNothing);
      }
    });
  }
}
