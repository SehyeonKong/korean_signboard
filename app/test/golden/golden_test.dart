@Tags(['golden'])
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/adapters/content/pack_dictionary_repository.dart';
import 'package:ganpan/adapters/content/pack_reader.dart';
import 'package:ganpan/l10n/app_localizations.dart';
import 'package:ganpan/ui/common/locales.dart';
import 'package:ganpan/ui/common/pack_image.dart';
import 'package:ganpan/ui/common/paper.dart';
import 'package:ganpan/ui/common/theme.dart';
import 'package:ganpan/ui/common/typography.dart';
import 'package:ganpan/ui/learn/learn_controller.dart';
import 'package:ganpan/ui/learn/widgets/card_faces.dart';
import 'package:ganpan/ui/providers.dart';
import 'package:ganpan/ui/route/arrival_view.dart';
import 'package:ganpan/ui/route/route_map_view.dart';
import 'package:ganpan_core/ganpan_core.dart';

/// 골든 테스트(AC-49): 카드 앞뒤 × en/zh-Hans × 라이트/다크, 도착 화면, 노선도.
/// 기준 이미지 갱신: flutter test --update-goldens --tags golden

Future<void> _loadFonts() async {
  for (final (family, files) in [
    ('IBMPlexSansKR', ['IBMPlexSansKR-Regular.ttf', 'IBMPlexSansKR-Bold.ttf']),
    ('IBMPlexMono', ['IBMPlexMono-Medium.ttf', 'IBMPlexMono-Bold.ttf']),
    ('NanumPen', ['NanumPenScript-Latin.ttf']),
  ]) {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$f').readAsBytesSync())));
    }
    await loader.load();
  }
  // 테스트 환경에는 시스템 대체 글꼴이 없어 간체자가 네모로 나온다 → macOS의 유니코드 글꼴을 대체로(테스트 전용)
  const cjk = '/System/Library/Fonts/Supplemental/Arial Unicode.ttf';
  if (File(cjk).existsSync()) {
    await (FontLoader('TestCJK')..addFont(Future.value(ByteData.sublistView(File(cjk).readAsBytesSync())))).load();
    GFonts.labelFallback = const [GFonts.body, 'TestCJK'];
  }
}

ThemeData _theme(Brightness b) {
  final base = buildTheme(b);
  return base.copyWith(textTheme: base.textTheme.apply(fontFamilyFallback: const ['TestCJK']));
}

final _pack = PackDictionaryRepository(BundledPackReader());

Widget _frame({required Brightness brightness, required Locale locale, required Widget child}) => ProviderScope(
      overrides: [
        dictionaryProvider.overrideWithValue(_pack),
        packTextProvider.overrideWithValue(_pack.readText),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: _theme(brightness),
        locale: locale,
        supportedLocales: SupportedLocales.all,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: GroundBackground(child: SafeArea(child: Align(alignment: Alignment.topCenter, child: child))),
        ),
      ),
    );

Future<CardView> _view(String id) async {
  final e = (await _pack.byId(id))!;
  return CardView(
    entry: e,
    category: (await _pack.categories()).resolve(e.categoryId),
    image: e.imageIds.isEmpty ? null : await _pack.image(e.imageIds.first),
    favorite: false,
    hasClip: e.audio?.keyword != null,
  );
}

Future<void> _settle(WidgetTester t, Iterable<String> images) async {
  await t.runAsync(() async {
    for (final p in images) {
      await precacheImage(packImage(p), t.element(find.byType(Scaffold)));
    }
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });
  await t.pump(const Duration(milliseconds: 600));
  await t.pump(const Duration(milliseconds: 600));
}

void main() {
  setUpAll(_loadFonts);

  for (final (brightness, mode) in [(Brightness.light, 'light'), (Brightness.dark, 'dark')]) {
    for (final (locale, lang) in [
      (const Locale('en'), 'en'),
      (const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'), 'zh'),
    ]) {
      testWidgets('카드 앞면 $lang $mode', (t) async {
        t.view.physicalSize = const Size(390, 844) * 3;
        t.view.devicePixelRatio = 3;
        addTearDown(t.view.reset);
        final v = (await t.runAsync(() => _view('yakguk')))!;
        await t.pumpWidget(_frame(
          brightness: brightness,
          locale: locale,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 30, 14, 0),
            child: SizedBox(height: 430, child: PostcardFront(view: v, onStar: null)),
          ),
        ));
        await _settle(t, [v.image!.path]);
        await expectLater(find.byType(Scaffold), matchesGoldenFile('goldens/card_front_${lang}_$mode.png'));
      });

      testWidgets('카드 뒷면 $lang $mode', (t) async {
        t.view.physicalSize = const Size(390, 844) * 3;
        t.view.devicePixelRatio = 3;
        addTearDown(t.view.reset);
        final v = (await t.runAsync(() => _view('yakguk')))!;
        await t.pumpWidget(_frame(
          brightness: brightness,
          locale: locale,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 30, 14, 0),
            child: SizedBox(
              height: 430,
              child: VisaBack(view: v, visaNo: 3, onStar: null, onSpeakKeyword: null, onSpeakSentence: null),
            ),
          ),
        ));
        await _settle(t, const []);
        await expectLater(find.byType(Scaffold), matchesGoldenFile('goldens/card_back_${lang}_$mode.png'));
      });
    }

    testWidgets('도착 화면 $mode', (t) async {
      t.view.physicalSize = const Size(390, 844) * 3;
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      final stops = (await t.runAsync(_pack.stops))!;
      final t0 = DateTime.utc(2026, 10, 21);
      final trip = TripProgress.begin(stops, t0).finishRound(stopId: 'incheon', stars: 2, now: t0, catalog: stops);
      final result = FinishResult(
        firstGood: 8,
        total: 10,
        stars: 2,
        stop: stops.byId('incheon'),
        nextStop: stops.byId('chinatown'),
        tripComplete: false,
        justCompleted: false,
        trip: trip,
        starSum: 2,
        stopCount: 40,
      );
      await t.pumpWidget(_frame(
        brightness: brightness,
        locale: const Locale('en'),
        child: ArrivalView(roundNo: 1, result: result, onRetry: () {}, onNext: () {}),
      ));
      await _settle(t, const []);
      await expectLater(find.byType(Scaffold), matchesGoldenFile('goldens/arrival_$mode.png'));
    });

    testWidgets('노선도 $mode', (t) async {
      t.view.physicalSize = const Size(390, 844) * 3;
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      final stops = (await t.runAsync(_pack.stops))!;
      final t0 = DateTime.utc(2026, 10, 21);
      var trip = TripProgress.begin(stops, t0);
      for (final (id, stars) in [('incheon', 3), ('chinatown', 2)]) {
        trip = trip.finishRound(stopId: id, stars: stars, now: t0, catalog: stops);
      }
      trip = trip.copyWith(currentStopId: 'myeongdong', roundNo: 2);
      final map = RouteMap(stops: stops, trip: trip, cleared: 2, starSum: 5, openRound: null);
      await t.pumpWidget(_frame(
        brightness: brightness,
        locale: const Locale('en'),
        child: RouteMapView(
          map: map,
          flyFrom: null,
          hasNextRound: true,
          onFly: () {},
          onPick: (_) {},
          onLanded: () {},
          onScope: () {},
        ),
      ));
      await _settle(t, const []);
      await expectLater(find.byType(Scaffold), matchesGoldenFile('goldens/route_$mode.png'));
    });
  }
}
