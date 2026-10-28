import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/camera_fakes.dart';
import '../support/test_app.dart';

Finder _tab(String label) => find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Future<void> _settle(WidgetTester t) async {
  await settleApp(t);
  await t.pump(const Duration(milliseconds: 400));
}

/// 브랜드 이름(GS25·한솥…)의 뜻을 낱말 뜻으로 오해하지 않게 BRAND로 표시한다(사용자 결정 10/27: 뜻은 그대로 + 꼬리표).
void main() {
  testWidgets('브랜드 카드 뒷면: 뜻 옆에 BRAND 꼬리표, 일반 카드에는 없음', (t) async {
    await t.pumpWidget(testApp(overrides: testOverrides(only: ['gs25'])));
    await _settle(t);
    await t.tap(find.byKey(const ValueKey('swipe-card')));
    await _settle(t);
    expect(find.text('Convenience store'), findsWidgets);
    expect(find.text('BRAND'), findsOneWidget);
  });

  testWidgets('일반 카드에는 BRAND 꼬리표가 없다', (t) async {
    await t.pumpWidget(testApp(overrides: testOverrides(only: ['yakguk'])));
    await _settle(t);
    await t.tap(find.byKey(const ValueKey('swipe-card')));
    await _settle(t);
    expect(find.text('BRAND'), findsNothing);
  });

  testWidgets('카메라 판: 브랜드는 "뜻 · brand"', (t) async {
    final feeds = FakeCameraFeeds();
    await t.pumpWidget(testApp(overrides: testOverrides(cameraFeeds: feeds)));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pump(const Duration(milliseconds: 600));
    await t.tap(_tab('CAMERA'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    for (var i = 0; i < 2; i++) {
      await t.runAsync(() async {
        feeds.last.push('한솥');
        await Future<void>.delayed(i == 0 ? const Duration(milliseconds: 420) : const Duration(milliseconds: 50));
      });
      await t.pump();
    }
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump(const Duration(milliseconds: 400));
    final plate = t.widgetList<Text>(find.byType(Text)).map((w) => w.data ?? '').firstWhere((s) => s.contains('Lunch box'), orElse: () => '');
    expect(plate.replaceAll('\n', ' '), 'Lunch box shop · brand');
  });

  testWidgets('첫 실행 안내: 브랜드 이름 카드는 BRAND로 표시된다고 알려준다', (t) async {
    await t.pumpWidget(testApp(overrides: testOverrides(onboarding: true)));
    await _settle(t);
    await t.tap(find.byKey(const ValueKey('ob-next')));
    await _settle(t);
    expect(find.textContaining('GS25'), findsOneWidget);
    expect(find.text('BRAND'), findsOneWidget);
  });
}
