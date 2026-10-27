import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/ui/common/tokens.dart';
import 'package:ganpan/ui/onboarding/onboarding_screen.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../../../packages/ganpan_core/test/fakes/fakes.dart';
import '../../support/test_app.dart';

Future<void> _settle(WidgetTester t) async {
  await t.pump();
  await settleApp(t);
  await t.pump(const Duration(milliseconds: 500));
}

Future<void> _next(WidgetTester t) async {
  await t.tap(find.byKey(const ValueKey('ob-next')));
  await t.pump(const Duration(milliseconds: 400));
  await _settle(t);
}

void main() {
  testWidgets('AC-50: 처음 열면 안내 4장 → 질문 → 고르고 Start → 1회차', (t) async {
    final study = InMemoryStudyRepository();
    await t.pumpWidget(testApp(overrides: testOverrides(study: study, onboarding: true)));
    await _settle(t);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Learn Korean from street signs'), findsOneWidget);
    await _next(t);
    expect(find.text('Tap to flip, swipe to sort'), findsOneWidget);
    await _next(t);
    expect(find.text('10 cards = one flight'), findsOneWidget);
    await _next(t);
    expect(find.text('Point your camera at a sign'), findsOneWidget);
    await _next(t);
    expect(find.text('How many times have you been to Korea?'), findsOneWidget);
    // 고르기 전에는 Start가 꺼져 있다
    expect(t.widget<FilledButton>(find.byKey(const ValueKey('ob-next'))).onPressed, isNull);
    await t.tap(find.byKey(const ValueKey('ob-visit-first')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('ob-next')));
    await _settle(t);
    await _settle(t);
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.text('Got it'), findsOneWidget);
    final p = (await t.runAsync(() => study.profile()))!;
    expect(p.visit, VisitExperience.first);
    expect(p.onboardedAt, isNotNull);
  });

  testWidgets('어느 장에서든 Skip → 질문, 질문에서 Skip → 답 없이 시작', (t) async {
    final study = InMemoryStudyRepository();
    await t.pumpWidget(testApp(overrides: testOverrides(study: study, onboarding: true)));
    await _settle(t);
    await _next(t);
    await t.tap(find.byKey(const ValueKey('ob-skip')));
    await t.pump(const Duration(milliseconds: 400));
    await _settle(t);
    expect(find.text('How many times have you been to Korea?'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('ob-skip')));
    await _settle(t);
    await _settle(t);
    expect(find.byType(OnboardingScreen), findsNothing);
    final p = (await t.runAsync(() => study.profile()))!;
    expect((p.visit, p.onboardedAt != null), (null, true));
  });

  testWidgets('두 번째 실행부터는 바로 회차 화면', (t) async {
    final study = InMemoryStudyRepository();
    await study.saveProfile(Profile(visit: VisitExperience.once, onboardedAt: DateTime.utc(2026)));
    await t.pumpWidget(testApp(overrides: testOverrides(study: study, onboarding: true)));
    await _settle(t);
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.text('Got it'), findsOneWidget);
  });

  testWidgets('설정 → Show intro again: 4장만(질문 없음), Done이면 설정으로', (t) async {
    await t.pumpWidget(testApp());
    await _settle(t);
    await t.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('SETTINGS')));
    await _settle(t);
    final list = find.ancestor(of: find.text('Theme'), matching: find.byType(Scrollable)).first;
    await t.scrollUntilVisible(find.byKey(const ValueKey('intro-again')), 200, scrollable: list);
    await t.ensureVisible(find.byKey(const ValueKey('intro-again')));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(const ValueKey('intro-again')));
    await _settle(t);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await _next(t);
    }
    expect(find.text('Done'), findsOneWidget);
    await _next(t);
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.text('Theme'), findsOneWidget);
  });

  testWidgets('첫 장에서 简体中文을 고르면 바로 중국어 UI, 설정에 저장', (t) async {
    final settings = InMemorySettingsRepository();
    await t.pumpWidget(testApp(overrides: testOverrides(settings: settings, onboarding: true)));
    await _settle(t);
    await t.tap(find.byKey(const ValueKey('ob-lang-zh')));
    await _settle(t);
    expect(find.text('通过街头招牌学韩语'), findsOneWidget);
    expect((await t.runAsync(() => settings.load()))!.uiLanguage, 'zh-Hans');
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('안내 칩 글자는 바탕과 다른 색(${mode.name})', (t) async {
      await t.pumpWidget(testApp(overrides: testOverrides(onboarding: true, themeMode: mode)));
      await _settle(t);
      void expectReadable(String text) {
        final label = find.text(text);
        final chip = find.ancestor(of: label, matching: find.byType(Container)).first;
        final bg = (t.widget<Container>(chip).decoration! as BoxDecoration).color;
        expect(t.widget<Text>(label).style!.color, isNot(bg), reason: text);
      }

      await _next(t);
      expectReadable('Tap to flip');
      await _next(t);
      expectReadable('10 × ✓ = ✈');
      await _next(t);
      expectReadable('📷 → Pharmacy');
    });
  }

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Skip 글자는 아래쪽 바탕과 대비 4.5:1 이상(${mode.name}, QA M5)', (t) async {
      await t.pumpWidget(testApp(overrides: testOverrides(onboarding: true, themeMode: mode)));
      await _settle(t);
      final ctx = t.element(find.byKey(const ValueKey('ob-skip')));
      final fg = TextButton.styleFrom().merge(t.widget<TextButton>(find.byKey(const ValueKey('ob-skip'))).style)
          .foregroundColor!
          .resolve({})!;
      final bottom = ctx.tokens.ground.last;
      double lum(Color c) => c.computeLuminance();
      final hi = lum(fg) > lum(bottom) ? lum(fg) : lum(bottom);
      final lo = lum(fg) > lum(bottom) ? lum(bottom) : lum(fg);
      expect((hi + 0.05) / (lo + 0.05), greaterThanOrEqualTo(4.5));
    });
  }
}
