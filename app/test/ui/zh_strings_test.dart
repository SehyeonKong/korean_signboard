import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ganpan/ui/settings/settings_screen.dart';

import '../support/test_app.dart';

Finder _tab(String label) => find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Future<void> _settle(WidgetTester t) async {
  await settleApp(t);
  await t.pump(const Duration(milliseconds: 400));
}

/// QA M3: 중국어 화면에 영어·한국어 문구가 섞이지 않는다.
void main() {
  const zh = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');
  Future<void> start(WidgetTester t) async {
    t.platformDispatcher.localesTestValue = const [zh];
    t.view.physicalSize = const Size(1080, 2220);
    t.view.devicePixelRatio = 2.75;
    addTearDown(() {
      t.platformDispatcher.clearLocalesTestValue();
      t.view.reset();
    });
    await t.pumpWidget(testApp());
    await _settle(t);
  }

  testWidgets('덱 탭: My Street가 중국어 이름', (t) async {
    await start(t);
    await t.tap(_tab('卡组'));
    await _settle(t);
    expect(find.textContaining(RegExp('my street', caseSensitive: false)), findsNothing);
    expect(find.text('街头卡片'), findsOneWidget);
  });

  testWidgets('설정: 번역 모델 줄에 한국어 단어가 없다', (t) async {
    await start(t);
    await t.tap(_tab('设置'));
    await _settle(t);
    expect(find.textContaining('한국어'), findsNothing);
    expect(find.textContaining('韩语 → 中文'), findsOneWidget);
  });

  testWidgets('사진 출처 화면: 중국어 문구로 조립, 영어 "Photo by" 없음', (t) async {
    await start(t);
    await t.tap(_tab('设置'));
    await _settle(t);
    await t.scrollUntilVisible(find.byKey(const ValueKey('open-credits')), 200,
        scrollable: find.descendant(of: find.byType(SettingsScreen), matching: find.byType(Scrollable)).first);
    await t.tap(find.byKey(const ValueKey('open-credits')));
    await _settle(t);
    await _settle(t);
    expect(find.textContaining('Photo by'), findsNothing);
    expect(find.textContaining('sign text edited'), findsNothing);
    expect(find.textContaining('照片：'), findsWidgets);
  });
}
