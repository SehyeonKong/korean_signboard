import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/ui/common/sign_photo.dart';
import 'package:ganpan_core/ganpan_core.dart';
import 'package:image/image.dart' as img;

import '../../../../packages/ganpan_core/test/fakes/fakes.dart';
import '../../support/test_app.dart';

final _t0 = DateTime.utc(2026, 10, 21, 9);

/// 진짜 JPEG(이미지 위젯이 디코드할 수 있게).
final _jpeg = img.encodeJpg(img.Image(width: 4, height: 3));

Finder _tab(String label) => find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Future<void> _settle(WidgetTester t) async {
  await t.pump();
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
  await t.pump(const Duration(milliseconds: 400));
}

Future<void> _openDeck(WidgetTester t, {InMemoryStudyRepository? study, InMemoryImageStore? images}) async {
  await t.pumpWidget(testApp(overrides: testOverrides(study: study, images: images)));
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await t.pump(const Duration(milliseconds: 600));
  await t.tap(_tab('DECK'));
  await _settle(t);
  await _settle(t);
}

Future<void> _segment(WidgetTester t, String name) async {
  await t.tap(find.byKey(ValueKey('deck-tab-$name')));
  await _settle(t);
}

void main() {
  _h2();
  testWidgets('빈 ★·My Street·Unknown은 안내 문구', (t) async {
    await _openDeck(t);
    expect(find.byKey(const ValueKey('cat-all')), findsOneWidget);
    await _segment(t, 'favs');
    expect(find.text('No favorites yet. Tap the star on a card.'), findsOneWidget);
    await _segment(t, 'street');
    expect(find.text('Nothing here yet. Add signs from the camera.'), findsOneWidget);
    await _segment(t, 'unknown');
    expect(find.text("Signs we couldn't explain will show up here."), findsOneWidget);
  });

  testWidgets('Decks: 카테고리 칩으로 거르고, 칸을 누르면 카드 상세, 덱에서 빼기·되돌리기(FR-DECK-06)', (t) async {
    final study = InMemoryStudyRepository();
    await _openDeck(t, study: study);
    await t.ensureVisible(find.byKey(const ValueKey('cat-medical')));
    await t.tap(find.byKey(const ValueKey('cat-medical')));
    await _settle(t);
    expect(find.byKey(const ValueKey('study-deck')), findsOneWidget);
    expect(find.byKey(const ValueKey('deck-cell-yakguk')), findsOneWidget);
    expect(find.byKey(const ValueKey('deck-cell-bunsik')), findsNothing);

    // 덱 칸 썸네일도 키워드 상자 중심(QA L3)
    expect(find.descendant(of: find.byKey(const ValueKey('deck-cell-yakguk')), matching: find.byType(SignPhoto)), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('deck-cell-yakguk')));
    await _settle(t);
    expect(find.byType(BottomSheet), findsOneWidget);
    // 시트가 통째로 스크롤된다: 버튼을 가운데로(아래 끝이면 스낵바에 가린다)
    await t.runAsync(() => Scrollable.ensureVisible(t.element(find.byKey(const ValueKey('deck-in-out'))), alignment: .3));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('deck-in-out')));
    await _settle(t);
    expect((await t.runAsync(() => study.card('yakguk')))!.inDeck, isFalse);
    expect(find.text('Put back in deck'), findsOneWidget);
    expect(find.text('Not in deck'), findsOneWidget);
    await t.runAsync(() => Scrollable.ensureVisible(t.element(find.byKey(const ValueKey('deck-in-out'))), alignment: .3));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('deck-in-out')));
    await _settle(t);
    expect((await t.runAsync(() => study.card('yakguk')))!.inDeck, isTrue);
  });

  testWidgets('★와 My Street 탭은 그 카드만, 사용자 사진은 카드 상세에서 지울 수 있다', (t) async {
    final study = InMemoryStudyRepository();
    final images = InMemoryImageStore();
    await t.runAsync(() async {
      await study.upsertCard(StudyCard(entryId: 'bunsik', favorite: true, updatedAt: _t0));
      await AddSignToDeck(study: study, images: images, clock: FixedClock(_t0))(
        'yakguk',
        jpeg: _jpeg,
      );
    });
    await _openDeck(t, study: study, images: images);
    await _segment(t, 'favs');
    expect(find.byKey(const ValueKey('deck-cell-bunsik')), findsOneWidget);
    expect(find.byKey(const ValueKey('deck-cell-yakguk')), findsNothing);
    await _segment(t, 'street');
    expect(find.byKey(const ValueKey('deck-cell-yakguk')), findsOneWidget);
    expect(find.text('MY STREET'), findsWidgets);

    await t.tap(find.byKey(const ValueKey('deck-cell-yakguk')));
    await _settle(t);
    expect(find.byKey(const ValueKey('photo-img-1')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('photo-delete-img-1')));
    await _settle(t);
    // 바로 지우지 않고 '되돌리기'를 준다(QA L1). 되돌리면 그대로
    expect(find.byKey(const ValueKey('photo-img-1')), findsNothing);
    await t.tap(find.text('Undo'));
    await _settle(t);
    await _settle(t);
    expect(find.byKey(const ValueKey('photo-img-1')), findsOneWidget);
    expect(await t.runAsync(() => study.cardImages('yakguk')), hasLength(1));
    // 다시 지우고 알림이 사라지면 실제로 지운다
    await t.tap(find.byKey(const ValueKey('photo-delete-img-1')));
    await _settle(t);
    await t.pump(const Duration(seconds: 5));
    await t.pump(const Duration(seconds: 1));
    await _settle(t);
    await _settle(t);
    expect(await t.runAsync(() => study.cardImages('yakguk')), isEmpty);
    expect(images.ids, isEmpty);
  });

  testWidgets('Unknown: 원문·기계 번역, 사전에 있으면 매칭 표시(AC-23), 지우기', (t) async {
    final study = InMemoryStudyRepository();
    final images = InMemoryImageStore();
    await t.runAsync(() async {
      final save = SaveUnknownSign(study: study, images: images, clock: FixedClock(_t0), ids: SeqIdGenerator(prefix: 'u'));
      await save('루나헤어', machineTranslation: 'Luna Hair', mtLocale: 'en', jpeg: _jpeg);
      // 저장할 때는 사전에 없던 글자가 팩 갱신으로 생긴 상황(여기선 이미 있는 '약국')
      await save('약국');
    });
    await _openDeck(t, study: study, images: images);
    await _segment(t, 'unknown');
    expect(find.text('루나헤어'), findsOneWidget);
    expect(find.text('Luna Hair'), findsOneWidget);
    expect(find.text('✓ Now in our dictionary · 약국'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('unknown-delete-u-1')));
    await _settle(t);
    expect(find.text('루나헤어'), findsNothing);
    await t.tap(find.text('Undo'));
    await _settle(t);
    await _settle(t);
    expect(find.text('루나헤어'), findsOneWidget, reason: '되돌리기(QA L1)');
    await t.tap(find.byKey(const ValueKey('unknown-delete-u-1')));
    await _settle(t);
    await t.pump(const Duration(seconds: 5));
    await t.pump(const Duration(seconds: 1));
    await _settle(t);
    await _settle(t);
    expect(find.text('루나헤어'), findsNothing);
    expect((await t.runAsync(() => study.unknowns()))!.map((u) => u.rawText), ['약국']);
    expect(images.ids, isEmpty);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('고른 탭 글자는 바탕과 다른 색(${mode.name})', (t) async {
      await t.pumpWidget(testApp(overrides: testOverrides(themeMode: mode)));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await t.pump(const Duration(milliseconds: 600));
      await t.tap(_tab('DECK'));
      await _settle(t);
      await _segment(t, 'street');
      final label = find.descendant(of: find.byKey(const ValueKey('deck-tab-street')), matching: find.byType(Text));
      final box = find.descendant(of: find.byKey(const ValueKey('deck-tab-street')), matching: find.byType(AnimatedContainer));
      final bg = (t.widget<AnimatedContainer>(box).decoration! as BoxDecoration).color;
      expect(t.widget<Text>(label).style!.color, isNot(bg));
    });
  }
}

void _h2() {
  testWidgets('지금 공부할 카드가 없는 ★ 덱에서 Study this deck → 범위를 바꾸지 않고 알린다 (QA H2)', (t) async {
    final study = InMemoryStudyRepository();
    final settings = InMemorySettingsRepository();
    await t.runAsync(() async {
      await study.upsertCard(StudyCard(entryId: 'bunsik', favorite: true, updatedAt: _t0));
      await study.putState(ReviewState(
        entryId: 'bunsik',
        phase: SrsPhase.review,
        due: _t0.add(const Duration(days: 3)),
        reps: 1,
      ));
    });
    await t.pumpWidget(testApp(overrides: testOverrides(study: study, settings: settings)));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pump(const Duration(milliseconds: 600));
    await t.tap(_tab('DECK'));
    await _settle(t);
    await _settle(t);
    await _segment(t, 'favs');
    await t.tap(find.text('Study this deck'));
    await _settle(t);
    expect(find.text('Nothing to study in this deck right now.'), findsOneWidget);
    expect((await t.runAsync(settings.load))!.studyScope, const ScopeAll());
  });
}
