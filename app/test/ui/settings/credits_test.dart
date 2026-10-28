import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/adapters/content/pack_dictionary_repository.dart';
import 'package:ganpan/adapters/content/pack_reader.dart';
import 'package:ganpan/l10n/app_localizations.dart';
import 'package:ganpan/ui/settings/credits_screen.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../support/test_app.dart';

Finder _tab(String label) => find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Future<void> _settle(WidgetTester t) async {
  await t.pump();
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await t.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('AC-24: 설정 → Photo credits에 팩의 모든 cc·edited 사진(같은 파일은 한 번)이 저작자 표시와 함께 나온다', (t) async {
    final pack = PackDictionaryRepository(BundledPackReader());
    final expected = (await t.runAsync(() async {
      final paths = <String, ImageAsset>{};
      for (final e in await pack.all()) {
        for (final id in e.imageIds) {
          final img = await pack.image(id);
          if (img != null && (img.source == ImageSource.cc || img.source == ImageSource.edited)) paths.putIfAbsent(img.path, () => img);
        }
      }
      return paths.values.toList();
    }))!;
    expect(expected, isNotEmpty);
    expect(expected.every((i) => (i.attribution ?? '').isNotEmpty), isTrue);

    await t.pumpWidget(testApp());
    await _settle(t);
    await t.tap(_tab('SETTINGS'));
    await _settle(t);
    await t.scrollUntilVisible(find.byKey(const ValueKey('open-credits')), 200,
        scrollable: find.ancestor(of: find.text('Theme'), matching: find.byType(Scrollable)).first);
    await t.tap(find.byKey(const ValueKey('open-credits')));
    await _settle(t);
    await _settle(t);

    final list = find.descendant(of: find.byType(CreditsScreen), matching: find.byType(Scrollable));
    expect(list, findsOneWidget);
    final seen = <String>{};
    final shownText = <String>{};
    for (var k = 0; k < 400; k++) {
      for (final e in find.byWidgetPredicate((w) => '${w.key}'.contains("'credit-")).evaluate()) {
        seen.add((e.widget.key! as ValueKey<String>).value.substring('credit-'.length));
      }
      for (final e in find.descendant(of: list, matching: find.byType(Text)).evaluate()) {
        shownText.add((e.widget as Text).data ?? '');
      }
      final pos = t.state<ScrollableState>(list).position;
      if (pos.pixels >= pos.maxScrollExtent) break;
      await t.drag(list, const Offset(0, -400));
      await t.pump();
    }
    expect(seen, {for (final i in expected) i.id});
    for (final img in expected) {
      expect(shownText, contains(creditLine(lookupAppLocalizations(const Locale('en')), img)), reason: img.id);
    }
  });
}
