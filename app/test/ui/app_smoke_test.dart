import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/l10n/app_localizations.dart';
import 'package:ganpan/ui/common/tokens.dart';

import '../support/test_app.dart';

Future<void> _pump(WidgetTester t, Widget w) async {
  await t.pumpWidget(w);
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await t.pump(const Duration(milliseconds: 600));
}

Finder _tab(String label) => find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

void main() {
  testWidgets('시작 화면은 Learn 탭(회차 화면)이고, 탭을 누르면 해당 화면으로 바뀐다', (t) async {
    await _pump(t, testApp());
    expect(find.text('Got it'), findsOneWidget);

    for (final tab in ['CAMERA', 'DECK', 'SETTINGS']) {
      await t.tap(_tab(tab));
      await t.pump(const Duration(milliseconds: 600));
      expect(find.widgetWithText(AppBar, tab[0] + tab.substring(1).toLowerCase()), findsOneWidget, reason: tab);
    }
    await t.tap(_tab('LEARN'));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Got it'), findsOneWidget);
  });

  testWidgets('기기 로케일이 zh_Hans면 간체 문자열을 쓴다', (t) async {
    t.platformDispatcher.localesTestValue = const [
      Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN'),
    ];
    addTearDown(t.platformDispatcher.clearLocalesTestValue);
    await _pump(t, testApp());
    final ctx = t.element(find.byType(NavigationBar));
    expect(AppLocalizations.of(ctx).localeName, 'zh_Hans');
    expect(find.text('学习'), findsWidgets);
  });

  testWidgets('themeMode가 dark면 다크 토큰(D1 밤 종이)을 쓴다', (t) async {
    await _pump(t, testApp(overrides: testOverrides(themeMode: ThemeMode.dark)));
    final ctx = t.element(find.byType(NavigationBar));
    expect(Theme.of(ctx).brightness, Brightness.dark);
    expect(ctx.tokens.paper, GanpanTokens.dark.paper);
  });
}
