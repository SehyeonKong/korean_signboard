import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/l10n/app_localizations.dart';
import 'package:ganpan/ui/app.dart';
import 'package:ganpan/ui/common/tokens.dart';
import 'package:ganpan/ui/providers.dart';

Widget _app({ThemeMode themeMode = ThemeMode.system}) => ProviderScope(
      overrides: [themeModeProvider.overrideWithValue(themeMode)],
      child: const GanpanApp(),
    );

void main() {
  testWidgets('시작 화면은 Learn 탭이고, 탭을 누르면 해당 화면으로 바뀐다', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Learn'), findsOneWidget);

    for (final tab in ['Camera', 'Deck', 'Settings', 'Learn']) {
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, tab), findsOneWidget, reason: '$tab 탭');
    }
  });

  testWidgets('기기 로케일이 zh_Hans면 간체 문자열을 쓴다', (tester) async {
    tester.platformDispatcher.localesTestValue = const [
      Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN'),
    ];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    final ctx = tester.element(find.byType(NavigationBar));
    expect(AppLocalizations.of(ctx).localeName, 'zh_Hans');
    expect(find.text('学习'), findsWidgets);
  });

  testWidgets('themeMode가 dark면 다크 토큰(D1 밤 종이)을 쓴다', (tester) async {
    await tester.pumpWidget(_app(themeMode: ThemeMode.dark));
    await tester.pumpAndSettle();

    final ctx = tester.element(find.byType(NavigationBar));
    expect(Theme.of(ctx).brightness, Brightness.dark);
    expect(ctx.tokens.paper, GanpanTokens.dark.paper);
  });
}
