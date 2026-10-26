import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

Finder _tab(String label) => find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Future<void> _settle(WidgetTester t) async {
  await t.pump();
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await t.pump(const Duration(milliseconds: 600));
}

void main() {
  testWidgets('AC-28: 기기 언어가 fr이면 UI는 en', (t) async {
    t.platformDispatcher.localesTestValue = const [Locale('fr', 'FR')];
    addTearDown(t.platformDispatcher.clearLocalesTestValue);
    await t.pumpWidget(testApp());
    await _settle(t);
    expect(find.text('Got it'), findsOneWidget);
    expect(find.text('LEARN'), findsOneWidget);
  });

  group('글자 200%에서 넘침 없음(NFR-A11Y)', () {
    for (final (name, tab) in [('Learn', 'LEARN'), ('Deck', 'DECK'), ('Settings', 'SETTINGS')]) {
      for (final locale in const [Locale('en'), Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans')]) {
        testWidgets('$name · ${locale.toLanguageTag()}', (t) async {
          t.platformDispatcher.localesTestValue = [locale];
          t.platformDispatcher.textScaleFactorTestValue = 2.0;
          t.view.physicalSize = const Size(1080, 2220);
          t.view.devicePixelRatio = 2.75; // 노트8: 약 393×807dp
          addTearDown(() {
            t.platformDispatcher.clearLocalesTestValue();
            t.platformDispatcher.clearTextScaleFactorTestValue();
            t.view.reset();
          });
          await t.pumpWidget(testApp());
          await _settle(t);
          final label = locale.languageCode == 'zh' ? {'LEARN': '学习', 'DECK': '卡组', 'SETTINGS': '设置'}[tab]! : tab;
          await t.tap(_tab(label));
          await _settle(t);
          expect(t.takeException(), isNull);
        });
      }
    }
  });
}
