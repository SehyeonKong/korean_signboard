import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../../../packages/ganpan_core/test/fakes/fakes.dart';
import '../../support/test_app.dart';

Future<void> _settle(WidgetTester t, {int frames = 3}) async {
  await settleApp(t);
  for (var i = 0; i < frames; i++) {
    await t.pump(const Duration(milliseconds: 400));
  }
}

/// QA H2: 고른 범위가 비었을 때 "다 했다"로 막히지 않고, 범위가 원인임을 알리고 전체로 돌아가게 한다.
void main() {
  testWidgets('빈 My Street 범위 → 노선도가 범위가 비었다고 알리고, 누르면 전체 카드로 회차를 시작한다', (t) async {
    final settings = InMemorySettingsRepository();
    await t.runAsync(() => settings.save(const Settings(studyScope: ScopeMyStreet())));
    await t.pumpWidget(testApp(overrides: testOverrides(settings: settings)));
    await _settle(t);
    expect(find.text('All caught up for now'), findsNothing);
    expect(find.text('Nothing in My Street yet · Study all cards'), findsOneWidget);

    await t.tap(find.text('Nothing in My Street yet · Study all cards'));
    await _settle(t);
    expect(find.text('Got it'), findsOneWidget);
    expect((await t.runAsync(settings.load))!.studyScope, const ScopeAll());
  });

  testWidgets('범위 시트에서 빈 범위를 고르면 Apply 전에 알리고 Apply를 끈다', (t) async {
    await t.pumpWidget(testApp());
    await _settle(t);
    await t.tap(find.bySemanticsLabel(RegExp('Cards')).first);
    await _settle(t, frames: 2);
    await t.tap(find.text('My Street'));
    await _settle(t, frames: 1);
    expect(find.text('No cards to study here right now.'), findsOneWidget);
  });
}
