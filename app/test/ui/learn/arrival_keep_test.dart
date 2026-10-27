import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../packages/ganpan_core/test/fakes/fakes.dart';
import '../../support/test_app.dart';

Future<void> _settle(WidgetTester t, {int frames = 3}) async {
  await settleApp(t);
  for (var i = 0; i < frames; i++) {
    await t.pump(const Duration(milliseconds: 400));
  }
}

Finder _tab(String label) => find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

/// QA M1: 도착 화면에서 버튼을 누르지 않고 다른 탭에 다녀와도 도착 화면이 남아 있다.
void main() {
  testWidgets('도착 화면 → 카메라 탭 → 학습 탭: 도착 화면 그대로', (t) async {
    await t.pumpWidget(testApp());
    await _settle(t);
    for (var i = 0; i < 10; i++) {
      await t.tap(find.text('Got it'));
      await _settle(t, frames: 2);
    }
    await _settle(t);
    expect(find.text('Next flight'), findsOneWidget);
    await t.tap(_tab('CAMERA'));
    await _settle(t);
    await t.tap(_tab('LEARN'));
    await _settle(t);
    expect(find.text('Next flight'), findsOneWidget);
    expect(find.text('Got it'), findsNothing);
  });

  testWidgets('도착 화면에서 앱이 내려갔다(프로세스 종료) 다시 열어도 도착 화면, 새 회차를 만들지 않는다', (t) async {
    final study = InMemoryStudyRepository();
    final settings = InMemorySettingsRepository();
    await t.pumpWidget(testApp(overrides: testOverrides(study: study, settings: settings)));
    await _settle(t);
    for (var i = 0; i < 10; i++) {
      await t.tap(find.text('Got it'));
      await _settle(t, frames: 2);
    }
    await _settle(t);
    expect(find.text('Next flight'), findsOneWidget);
    // 새 ProviderScope = 새 프로세스(저장소는 그대로)
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(testApp(overrides: testOverrides(study: study, settings: settings)));
    await _settle(t);
    expect(find.text('Next flight'), findsOneWidget);
    expect(find.text('Got it'), findsNothing);
    expect((await t.runAsync(study.trip))!.roundNo, 1);
  });
}
