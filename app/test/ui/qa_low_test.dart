import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/adapters/content/pack_dictionary_repository.dart';
import 'package:ganpan/adapters/content/pack_reader.dart';
import 'package:ganpan/app_version.dart';
import 'package:ganpan/ui/settings/settings_screen.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../../packages/ganpan_core/test/fakes/fakes.dart';

import '../support/fonts.dart';
import '../support/test_app.dart';

Finder _tab(String label) => find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Future<void> _settle(WidgetTester t) async {
  await settleApp(t);
  await t.pump(const Duration(milliseconds: 400));
}

/// QA 낮음 항목 중 화면 동작(L7·L9·L10).
void main() {
  setUpAll(loadTestFonts);
  testWidgets('L7: 중국어 안내 3쪽의 회차 표시는 실제 티켓과 같은 轮次', (t) async {
    t.platformDispatcher.localesTestValue = const [Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans')];
    addTearDown(t.platformDispatcher.clearLocalesTestValue);
    await t.pumpWidget(testApp(overrides: testOverrides(onboarding: true)));
    await _settle(t);
    for (var i = 0; i < 2; i++) {
      await t.tap(find.byKey(const ValueKey('ob-next')));
      await _settle(t);
    }
    expect(find.text('ROUND 02'), findsNothing);
    expect(find.text('轮次 02'), findsOneWidget);
  });

  testWidgets('L9: 설정 → 오픈소스 라이선스 화면에 앱 버전이 나온다', (t) async {
    await t.pumpWidget(testApp());
    await _settle(t);
    await t.tap(_tab('SETTINGS'));
    await _settle(t);
    final scroll = find.descendant(of: find.byType(SettingsScreen), matching: find.byType(Scrollable)).first;
    await t.scrollUntilVisible(find.text('Open-source licenses'), 200, scrollable: scroll);
    expect(find.textContaining('Ganpan $kAppVersion'), findsOneWidget);
  });

  testWidgets('L10: 덱 탭에서 뒤로가기 → 앱을 닫지 않고 학습 탭으로', (t) async {
    await t.pumpWidget(testApp());
    await _settle(t);
    await t.tap(_tab('DECK'));
    await _settle(t);
    final handled = await t.binding.handlePopRoute();
    await _settle(t);
    expect(handled, isTrue);
    expect(find.text('Got it'), findsOneWidget);
  });

  testWidgets('L8: 설정의 토글은 이름을 읽고, 칩은 선택 상태와 누르기를 한 노드에', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(testApp());
    await _settle(t);
    await t.tap(_tab('SETTINGS'));
    await _settle(t);
    for (final sw in t.widgetList<Switch>(find.byType(Switch))) {
      expect(t.getSemantics(find.byWidget(sw)).label, isNotEmpty);
    }
    final chip = t.getSemantics(find.byKey(const ValueKey('stable-400'))).getSemanticsData();
    expect(chip.flagsCollection.isSelected, Tristate.isTrue);
    expect(chip.hasAction(SemanticsAction.tap), isTrue);
    expect(chip.label, '0.4s');
    h.dispose();
  });

  testWidgets('L6: 덱 상단 탭 글자끼리 붙지 않는다(노트8 폭, 글자 1.1)', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.1;
    t.view.physicalSize = const Size(1080, 2220);
    t.view.devicePixelRatio = 2.75;
    addTearDown(() {
      t.platformDispatcher.clearTextScaleFactorTestValue();
      t.view.reset();
    });
    await t.pumpWidget(testApp());
    await _settle(t);
    await t.tap(_tab('DECK'));
    await _settle(t);
    await t.tap(find.byKey(const ValueKey('deck-tab-favs')));
    await _settle(t);
    final labels = ['DECKS', '★ FAVORITES', 'MY STREET', 'UNKNOWN'].map((s) => t.getRect(find.text(s))).toList();
    for (var i = 0; i + 1 < labels.length; i++) {
      expect(labels[i + 1].left - labels[i].right, greaterThanOrEqualTo(12), reason: '$i ↔ ${i + 1}');
    }
  });

  for (final stop in [0, 1, 2]) {
    testWidgets('L6: 학습 탭에서 노선도로 들어오면 제목이 잘리지 않는다(정거장 ${stop + 1})', (t) async {
      t.view.physicalSize = const Size(1080, 2220);
      t.view.devicePixelRatio = 2.75;
      addTearDown(t.view.reset);
      final study = InMemoryStudyRepository();
      final dict = PackDictionaryRepository(BundledPackReader());
      final stops = (await t.runAsync(dict.stops))!;
      final t0 = DateTime.utc(2026, 10, 1);
      await t.runAsync(() => study.saveTrip(TripProgress(
            currentStopId: stops.ordered[stop].id,
            roundNo: stop,
            records: {
              for (final s in stops.ordered.take(stop))
                s.id: StopRecord(bestStars: 3, clearedAt: t0, firstSeenAt: t0, visitedAt: t0),
            },
          )));
      await t.pumpWidget(testApp(overrides: testOverrides(study: study)));
      await _settle(t);
      await t.tap(find.bySemanticsLabel(RegExp('^Route map')));
      await _settle(t);
      await _settle(t);
      // 제목은 다 보이거나(맨 위) 아예 위로 지나가야 한다. 반쯤 잘린 채 시작하지 않는다.
      final title = t.getRect(find.text('My route'));
      final kicker = t.getRect(find.text('KOREA TRIP · 40 STOPS'));
      expect(kicker.top >= 0 || title.bottom <= 0, isTrue, reason: 'kicker ${kicker.top}, title ${title.bottom}');
    });
  }
}
