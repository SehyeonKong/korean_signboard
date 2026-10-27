import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/ui/camera/plate_layer.dart';
import 'package:ganpan/ui/common/sign_photo.dart';
import 'package:ganpan/ui/learn/widgets/card_faces.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../../../packages/ganpan_core/test/fakes/fakes.dart';
import '../../support/camera_fakes.dart';
import '../../support/test_app.dart';

Finder _tab(String label) => find.descendant(of: find.byType(NavigationBar), matching: find.text(label));
final _preview = find.byKey(const ValueKey('fake-preview'));

/// 카메라를 끌 때 기다리는 스트림 구독 취소 Future는 루트 존에서 끝나 가짜 시간으로는 안 넘어간다.
Future<void> _settle(WidgetTester t) async {
  await t.runAsync(() => Future<void>.delayed(Duration.zero));
  await t.pump();
}

Future<void> _start(WidgetTester t, FakeCameraPermission p, FakeCameraFeeds feeds) async {
  await t.pumpWidget(testApp(overrides: testOverrides(cameraPermission: p, cameraFeeds: feeds)));
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await t.pump(const Duration(milliseconds: 600));
  await t.tap(_tab('CAMERA'));
  await t.pump();
  await t.pump(const Duration(milliseconds: 600));
}

void main() {
  late FakeCameraFeeds feeds;
  setUp(() => feeds = FakeCameraFeeds());

  testWidgets('권한이 있으면 카메라 탭을 열 때 프리뷰가 나온다', (t) async {
    await _start(t, FakeCameraPermission(CameraPermissionStatus.granted), feeds);
    expect(_preview, findsOneWidget);
    expect(find.text('Point at a sign'), findsOneWidget);
    expect(feeds.log, ['open'], reason: 'Learn 탭에 있는 동안에는 열지 않는다');
  });

  testWidgets('권한이 없으면 설명 화면을 먼저 보여주고, Allow camera로 권한을 묻는다(FR-CAM-01)', (t) async {
    final p = FakeCameraPermission(CameraPermissionStatus.denied, onRequest: CameraPermissionStatus.granted);
    await _start(t, p, feeds);
    expect(find.text('Read signs with your camera'), findsOneWidget);
    expect(p.requests, 0, reason: '설명 없이 바로 묻지 않는다');

    await t.tap(find.text('Allow camera'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(p.requests, 1);
    expect(_preview, findsOneWidget);
  });

  testWidgets('권한을 거부하면 설명 화면과 설정 버튼이 나오고 크래시하지 않는다(AC-13)', (t) async {
    final p = FakeCameraPermission(CameraPermissionStatus.denied);
    await _start(t, p, feeds);
    await t.tap(find.text('Allow camera'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));

    expect(t.takeException(), isNull);
    expect(find.text('Camera access is off'), findsOneWidget);
    expect(find.text('Allow camera'), findsOneWidget, reason: '한 번 거부는 다시 물을 수 있다');
    await t.tap(find.text('Open settings'));
    await t.pump();
    expect(p.settingsOpened, 1);
    expect(feeds.created, 0);
  });

  testWidgets('영구 거부면 Open settings만 보이고, 설정에서 켜고 돌아오면 프리뷰가 나온다', (t) async {
    final p = FakeCameraPermission(CameraPermissionStatus.permanentlyDenied);
    await _start(t, p, feeds);
    expect(find.text('Camera access is off'), findsOneWidget);
    expect(find.text('Allow camera'), findsNothing);
    await t.tap(find.text('Open settings'));
    await t.pump();

    p.current = CameraPermissionStatus.granted;
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await t.pump();
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(_preview, findsOneWidget);
  });

  testWidgets('다른 탭으로 가면 카메라를 닫고, 돌아오면 다시 연다(생명주기)', (t) async {
    await _start(t, FakeCameraPermission(CameraPermissionStatus.granted), feeds);
    await t.tap(_tab('DECK'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    await _settle(t);
    expect(feeds.log, ['open', 'close']);

    await t.tap(_tab('CAMERA'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(feeds.log, ['open', 'close', 'open']);
    expect(_preview, findsOneWidget);
  });

  testWidgets('앱이 백그라운드로 가면 카메라를 닫고, 돌아오면 다시 연다', (t) async {
    await _start(t, FakeCameraPermission(CameraPermissionStatus.granted), feeds);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pump();
    await _settle(t);
    expect(feeds.log, ['open', 'close']);

    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(feeds.log, ['open', 'close', 'open']);
    expect(_preview, findsOneWidget);
  });

  testWidgets('카메라를 못 열면 오류 화면, Retry로 다시 연다(설계서 8장)', (t) async {
    feeds.failNext = true;
    await _start(t, FakeCameraPermission(CameraPermissionStatus.granted), feeds);
    expect(find.text("Couldn't start the camera"), findsOneWidget);
    await t.tap(find.text('Retry'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(_preview, findsOneWidget);
  });

  testWidgets('카메라가 켜지면 프레임을 인식기에 넘긴다(D27)', (t) async {
    final ocr = FakeRecognizers();
    await t.pumpWidget(testApp(overrides: testOverrides(cameraFeeds: feeds, recognizers: ocr)));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pump(const Duration(milliseconds: 600));
    expect(ocr.made, isEmpty, reason: 'Learn 탭에서는 인식기를 만들지 않는다');
    await t.tap(_tab('CAMERA'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    feeds.last.push('약국');
    await t.pump();
    expect(ocr.last.seen, ['약국']);
  });

  testWidgets('번역 모델이 없으면 배너, Download를 누르면 받고 배너가 사라진다(FR-MT-02·03)', (t) async {
    final mt = TableTranslator();
    await t.pumpWidget(testApp(overrides: testOverrides(cameraFeeds: feeds, translator: mt)));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pump(const Duration(milliseconds: 600));
    await t.tap(_tab('CAMERA'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Download translation (≈50\u00a0MB)'), findsOneWidget);

    await t.tap(find.text('Download'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Download translation (≈50\u00a0MB)'), findsNothing);
    expect(find.text('Translation ready'), findsOneWidget);
    expect(await mt.modelState('en'), ModelState.ready);
  });

  testWidgets('모델이 이미 있으면 배너 없음', (t) async {
    final mt = TableTranslator(models: {'en'});
    await t.pumpWidget(testApp(overrides: testOverrides(cameraFeeds: feeds, translator: mt)));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pump(const Duration(milliseconds: 600));
    await t.tap(_tab('CAMERA'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Download translation (≈50\u00a0MB)'), findsNothing);
  });

  group('판 레이어(D33)', () {
    /// 카메라 탭까지 열고, [text]를 0.42초 간격 세 번 보여 안정시킨다(기계 번역 판은 세 번 읽혀야 뜬다).
    Future<FakeRecognizers> openAndShow(WidgetTester t, String text, {TableTranslator? mt}) async {
      final ocr = FakeRecognizers();
      await t.pumpWidget(testApp(overrides: testOverrides(cameraFeeds: feeds, recognizers: ocr, translator: mt)));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await t.pump(const Duration(milliseconds: 600));
      await t.tap(_tab('CAMERA'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
      for (var i = 0; i < 3; i++) {
        await t.runAsync(() async {
          feeds.last.push(text);
          await Future<void>.delayed(i < 2 ? const Duration(milliseconds: 420) : const Duration(milliseconds: 50));
        });
        await t.pump();
      }
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump(const Duration(milliseconds: 400));
      return ocr;
    }

    testWidgets('모델 없이도 사전 줄은 덮고(label, 📖) 배너가 보인다(AC-37·39)', (t) async {
      await openAndShow(t, '약국');
      expect(find.text('Pharmacy'), findsOneWidget);
      expect(find.byKey(const ValueKey('plate-book')), findsOneWidget);
      expect(find.text('Download translation (≈50\u00a0MB)'), findsOneWidget);
      expect(find.text('powered by Google Translate').hitTestable(), findsNothing, reason: '기계 번역 판이 없으면 숨김');
    });

    testWidgets('사전에 없는 줄은 모델이 있으면 기계 번역 판 + 출처 표기(AC-37·43)', (t) async {
      await openAndShow(t, '루나헤어', mt: TableTranslator(table: {('루나헤어', 'en'): 'Luna Hair'}, models: {'en'}));
      expect(find.text('Luna Hair'), findsOneWidget);
      expect(find.byKey(const ValueKey('plate-book')), findsNothing);
      expect(find.text('powered by Google Translate'), findsOneWidget);
      final vis = t.widget<Visibility>(find.ancestor(of: find.text('powered by Google Translate'), matching: find.byType(Visibility)).first);
      expect(vis.visible, isTrue);
    });

    testWidgets('QA L4: 화면 가장자리 간판의 판도 화면 안에, 판이 있으면 "Point at a sign" 안내는 숨김', (t) async {
      final ocr = FakeRecognizers();
      await t.pumpWidget(testApp(overrides: testOverrides(cameraFeeds: feeds, recognizers: ocr)));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await t.pump(const Duration(milliseconds: 600));
      await t.tap(_tab('CAMERA'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
      expect(find.text('Point at a sign').hitTestable(), findsOneWidget);
      const edge = [(0.0, 560.0), (90.0, 560.0), (90.0, 640.0), (0.0, 640.0)];
      for (var i = 0; i < 3; i++) {
        await t.runAsync(() async {
          feeds.last.push(('약국', edge));
          await Future<void>.delayed(i == 0 ? const Duration(milliseconds: 420) : const Duration(milliseconds: 50));
        });
        await t.pump();
      }
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      for (var i = 0; i < 5; i++) {
        await t.pump(const Duration(milliseconds: 200));
      }
      final plate = t.getRect(find.byWidgetPredicate((w) => '${w.key}'.contains("'plate-") && w.key != const ValueKey('plate-layer') && w.key != const ValueKey('plate-book')).first);
      final screen = t.getRect(find.byType(PlateLayer));
      expect(plate.left, greaterThanOrEqualTo(screen.left), reason: '$plate');
      expect(plate.right, lessThanOrEqualTo(screen.right), reason: '$plate');
      expect(find.text('Point at a sign').hitTestable(), findsNothing);
    });

    testWidgets('간판 상자가 프레임마다 조금씩(20% 안) 달라도 판 글자 크기가 그대로다(사용자 보고 10/27)', (t) async {
      final ocr = FakeRecognizers();
      await t.pumpWidget(testApp(overrides: testOverrides(cameraFeeds: feeds, recognizers: ocr)));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await t.pump(const Duration(milliseconds: 600));
      await t.tap(_tab('CAMERA'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
      const a = [(160.0, 560.0), (560.0, 560.0), (560.0, 680.0), (160.0, 680.0)];
      const b = [(150.0, 552.0), (585.0, 552.0), (585.0, 690.0), (150.0, 690.0)]; // 가로 +9%, 세로 +15%
      final sizes = <double>{};
      for (var i = 0; i < 8; i++) {
        await t.runAsync(() async {
          feeds.last.push(('약국', i.isEven ? a : b));
          await Future<void>.delayed(const Duration(milliseconds: 420));
        });
        for (var k = 0; k < 4; k++) {
          await t.pump(const Duration(milliseconds: 100));
        }
        if (i >= 2) sizes.add(t.widget<Text>(find.text('Pharmacy')).style!.fontSize!);
      }
      expect(sizes, hasLength(1), reason: '$sizes');
    });

    testWidgets('QA L8: 원문 버튼과 번역 판은 이름을 한 번만 읽는다', (t) async {
      final h = t.ensureSemantics();
      await openAndShow(t, '약국');
      final orig = t.getSemantics(find.bySemanticsLabel(RegExp('Original'))).label;
      expect(RegExp('Original').allMatches(orig), hasLength(1), reason: orig);
      final plate = t.getSemantics(find.bySemanticsLabel(RegExp('Pharmacy')).first).label;
      expect(RegExp('Pharmacy').allMatches(plate), hasLength(1), reason: plate);
      h.dispose();
    });

    testWidgets('원문 버튼: 누르고 있는 동안 판을 숨기고, 떼면 다시 보인다(AC-41). 짧게 탭하면 토글', (t) async {
      await openAndShow(t, '약국');
      double opacity() => t.widget<AnimatedOpacity>(find.byKey(const ValueKey('plate-layer'))).opacity;
      expect(opacity(), 1);

      final g = await t.startGesture(t.getCenter(find.text('Original')));
      await t.pump(const Duration(milliseconds: 400));
      expect(opacity(), 0);
      await g.up();
      await t.pump(const Duration(milliseconds: 200));
      expect(opacity(), 1, reason: '길게 누르다 떼면 다시 보임');

      await t.tap(find.text('Original'));
      await t.pump(const Duration(milliseconds: 200));
      expect(opacity(), 0, reason: '짧게 탭하면 켜진 채로');
      await t.tap(find.text('Original'));
      await t.pump(const Duration(milliseconds: 200));
      expect(opacity(), 1);
    });

    testWidgets('판 색은 줄 바깥 고리에서, 글자 색은 대비가 큰 쪽', (t) async {
      await openAndShow(t, '약국');
      final text = t.widget<Text>(find.text('Pharmacy'));
      expect(text.style!.color, const Color(0xFFFFFFFF), reason: '빨간 판(200,30,30)에는 흰 글자');
    });

    testWidgets('줄을 잃으면 판이 사라진다(AC-17 뒷부분)', (t) async {
      await openAndShow(t, '약국');
      expect(find.text('Pharmacy'), findsOneWidget);
      await t.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 1600));
        feeds.last.push('세탁소');
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      for (var i = 0; i < 3; i++) {
        await t.pump(const Duration(milliseconds: 200));
      }
      expect(find.text('Pharmacy'), findsNothing, reason: '잃은 판은 0.3초 동안 사라진다');
    });
  });
  group('시트(D34)', () {
    Future<void> openAndShow(WidgetTester t, String text, {TableTranslator? mt, InMemoryStudyRepository? study}) async {
      await t.pumpWidget(testApp(
          overrides: testOverrides(cameraFeeds: feeds, recognizers: FakeRecognizers(), translator: mt, study: study)));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await t.pump(const Duration(milliseconds: 600));
      await t.tap(_tab('CAMERA'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
      for (var i = 0; i < 3; i++) {
        await t.runAsync(() async {
          feeds.last.push(text);
          await Future<void>.delayed(i < 2 ? const Duration(milliseconds: 420) : const Duration(milliseconds: 50));
        });
        await t.pump();
      }
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump(const Duration(milliseconds: 400));
    }

    Future<void> settleSheet(WidgetTester t) async {
      await t.pump();
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await t.pump(const Duration(milliseconds: 400));
    }

    testWidgets('학습 간판 판을 탭하면 상세 시트(키워드·label·발음·문장, 원문이 같으면 Read as 없음)', (t) async {
      await openAndShow(t, '약국');
      await t.tap(find.text('Pharmacy'));
      await settleSheet(t);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.descendant(of: find.byType(BottomSheet), matching: find.text('약국')), findsOneWidget);
      expect(find.byKey(const ValueKey('read-as')), findsNothing);
      expect(find.bySemanticsLabel('Play pronunciation'), findsOneWidget);
    });

    testWidgets('부분 포함 줄은 Read as: 원문 → 키워드', (t) async {
      await openAndShow(t, '온누리약국');
      await t.tap(find.textContaining('Pharmacy'));
      await settleSheet(t);
      expect(find.byKey(const ValueKey('read-as')), findsOneWidget);
      expect(find.textContaining('온누리약국', findRichText: true), findsWidgets);
    });

    testWidgets('상세 시트 ☆를 누르면 즐겨찾기로 저장된다', (t) async {
      final study = InMemoryStudyRepository();
      await openAndShow(t, '약국', study: study);
      await t.tap(find.text('Pharmacy'));
      await settleSheet(t);
      await t.tap(find.descendant(of: find.byType(BottomSheet), matching: find.byType(StarButton)));
      await settleSheet(t);
      expect((await t.runAsync(() => study.card('yakguk')))?.favorite, isTrue);
    });

    testWidgets('판 글자는 시스템 글자 배율을 따르지 않는다(TextFit이 판에 맞춘 크기, 노트8 1.1배에서 잘림)', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await openAndShow(t, '약국');
      final text = t.widget<Text>(find.text('Pharmacy'));
      expect(text.textScaler, TextScaler.noScaling);
    });

    testWidgets('AC-19·20: Add to deck → My Street 카드와 크롭 사진, 다시 누르면 사진만 +1', (t) async {
      final study = InMemoryStudyRepository();
      await openAndShow(t, '약국', study: study);
      await t.tap(find.text('Pharmacy'));
      await settleSheet(t);
      await t.runAsync(() => Scrollable.ensureVisible(t.element(find.byKey(const ValueKey('add-to-deck'))), alignment: .3));
      await t.pump();
      expect(find.text('+ Add to deck'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('add-to-deck')));
      await settleSheet(t);
      final card = (await t.runAsync(() => study.card('yakguk')))!;
      expect(card.streetAddedAt, isNotNull);
      final imgs = (await t.runAsync(() => study.cardImages('yakguk')))!;
      expect(imgs, hasLength(1));
      final asset = (await t.runAsync(() => study.userImage(imgs.single.imageId)))!;
      expect(asset.keywordBox, isNotNull);
      expect(find.text('Added to My Street'), findsOneWidget);
      expect(find.text('In deck ✓ · Add photo'), findsOneWidget);

      await t.runAsync(() => Scrollable.ensureVisible(t.element(find.byKey(const ValueKey('add-to-deck'))), alignment: .3));
      await t.pump();
      await t.tap(find.byKey(const ValueKey('add-to-deck')));
      await settleSheet(t);
      expect((await t.runAsync(() => study.cardImages('yakguk')))!, hasLength(2));
      expect((await t.runAsync(() => study.cards()))!, hasLength(1));
      expect(find.text('Photo added'), findsOneWidget);
    });

    testWidgets('Save for later → Unknown에 원문·기계 번역·사진 저장, 버튼은 Saved ✓로 꺼짐(QA L2)', (t) async {
      final study = InMemoryStudyRepository();
      await openAndShow(t, '루나헤어',
          study: study, mt: TableTranslator(table: {('루나헤어', 'en'): 'Luna Hair'}, models: {'en'}));
      await t.tap(find.text('Luna Hair'));
      await settleSheet(t);
      await t.tap(find.byKey(const ValueKey('save-later')));
      await settleSheet(t);
      final u = (await t.runAsync(() => study.unknowns()))!.single;
      expect((u.rawText, u.machineTranslation, u.mtLocale), ('루나헤어', 'Luna Hair', 'en'));
      expect(u.imageId, isNotNull);
      expect(find.text('Saved. Find it in Deck → Unknown.'), findsOneWidget);
      expect(find.descendant(of: find.byKey(const ValueKey('save-later')), matching: find.text('Saved ✓')), findsOneWidget);
      expect(t.widget<FilledButton>(find.descendant(of: find.byKey(const ValueKey('save-later')), matching: find.byType(FilledButton))).onPressed,
          isNull);
      expect((await t.runAsync(() => study.unknowns()))!, hasLength(1));
    });

    testWidgets('AC-21·22: Quiz를 켜면 번역 판 대신 "?", 보기 4개·정답 1개, 틀린 뒤 추가하면 우선 큐, SRS 기록 없음',
        (t) async {
      final study = InMemoryStudyRepository();
      await openAndShow(t, '약국', study: study);
      expect(find.text('Pharmacy'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('cam-quiz')));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('Pharmacy'), findsNothing);
      expect(find.text('Tap a ? to guess what the sign means'), findsOneWidget);
      final badge = find.byWidgetPredicate((w) => w.key is ValueKey && '${(w.key! as ValueKey).value}'.startsWith('quiz-'));
      expect(badge, findsOneWidget);

      await t.tap(badge);
      await settleSheet(t);
      expect(find.text('What does this sign mean?'.toUpperCase()), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        expect(find.byKey(ValueKey('quiz-opt-$i')), findsOneWidget);
      }
      // 준비한 난수가 0뿐이라 정답은 0번 자리
      expect(find.descendant(of: find.byKey(const ValueKey('quiz-opt-0')), matching: find.text('Pharmacy')), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('quiz-opt-1')));
      await settleSheet(t);
      expect(find.text('NOT QUITE.'), findsNothing);
      expect(find.text('Not quite.'), findsOneWidget);
      expect(find.byKey(const ValueKey('quiz-reveal')), findsOneWidget);
      expect((await t.runAsync(() => study.quizLogs()))!.single.correct, isFalse);

      final list = find.descendant(of: find.byType(BottomSheet), matching: find.byType(Scrollable)).first;
      await t.scrollUntilVisible(find.byKey(const ValueKey('add-to-deck')), 200, scrollable: list);
      await t.drag(list, const Offset(0, -300));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('+ Add and study it first'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('add-to-deck')));
      await settleSheet(t);
      expect((await t.runAsync(() => study.card('yakguk')))?.streetAddedAt, isNotNull);
      expect(await t.runAsync(() => study.priority()), ['yakguk']);
      expect(await t.runAsync(() => study.logs('yakguk')), isEmpty);
      expect(await t.runAsync(() => study.state('yakguk')), isNull);
    });

    testWidgets('기계 번역 판을 탭하면 간단 시트: 원문·번역·Machine translation 표기(AC-43)', (t) async {
      await openAndShow(t, '루나헤어', mt: TableTranslator(table: {('루나헤어', 'en'): 'Luna Hair'}, models: {'en'}));
      await t.tap(find.text('Luna Hair'));
      await settleSheet(t);
      final sheet = find.byType(BottomSheet);
      expect(find.descendant(of: sheet, matching: find.text('루나헤어')), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text('Luna Hair')), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text('Machine translation · powered by Google Translate')), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text('Save for later')), findsOneWidget);
    });
  });
  testWidgets('상세 시트의 비슷한 간판을 누르면 그 항목 상세로 바뀌고 Back으로 돌아온다(D35, FR-SIMILAR-04)', (t) async {
    final ocr = FakeRecognizers();
    await t.pumpWidget(testApp(overrides: testOverrides(cameraFeeds: feeds, recognizers: ocr)));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pump(const Duration(milliseconds: 600));
    await t.tap(_tab('CAMERA'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    for (var i = 0; i < 2; i++) {
      await t.runAsync(() async {
        feeds.last.push('약국');
        await Future<void>.delayed(i == 0 ? const Duration(milliseconds: 420) : const Duration(milliseconds: 50));
      });
      await t.pump();
    }
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text('Pharmacy'));
    for (var i = 0; i < 3; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await t.pump(const Duration(milliseconds: 200));
    }
    final sheet = find.byType(BottomSheet);
    expect(find.descendant(of: sheet, matching: find.text('SIMILAR SIGNS')), findsOneWidget);
    final chigwa = find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('similar-chigwa'));
    expect(chigwa, findsOneWidget, reason: '약국의 related = 치과');
    // 썸네일은 가운데가 아니라 키워드 상자를 중심으로 자른다(QA L3)
    final thumb = t.widget<SignPhoto>(find.descendant(of: chigwa, matching: find.byType(SignPhoto)));
    expect(thumb.box, isNotNull);

    await t.ensureVisible(chigwa);
    await t.tap(chigwa);
    for (var i = 0; i < 3; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(find.descendant(of: sheet, matching: find.text('치과')), findsWidgets);
    expect(find.text('Back'), findsOneWidget);
    await t.tap(find.text('Back'));
    for (var i = 0; i < 2; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Back'), findsNothing);
    expect(find.descendant(of: sheet, matching: find.text('약국')), findsWidgets);
  });

  testWidgets('2분 동안 조작이 없으면 카메라를 닫고 "Tap to resume", 탭하면 다시 켠다(FR-CAM-08)', (t) async {
    await _start(t, FakeCameraPermission(CameraPermissionStatus.granted), feeds);
    await t.pump(const Duration(seconds: 119));
    expect(_preview, findsOneWidget);
    await t.pump(const Duration(seconds: 2));
    await _settle(t);
    expect(find.text('Tap to resume'), findsOneWidget);
    expect(feeds.log, ['open', 'close']);

    await t.tap(find.text('Tap to resume'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(_preview, findsOneWidget);
  });

  testWidgets('화면을 만지면 대기 타이머가 다시 시작된다', (t) async {
    await _start(t, FakeCameraPermission(CameraPermissionStatus.granted), feeds);
    await t.pump(const Duration(seconds: 100));
    await t.tapAt(const Offset(200, 300));
    await t.pump(const Duration(seconds: 100));
    expect(_preview, findsOneWidget);
  });

  testWidgets('플래시·일시정지 버튼', (t) async {
    await _start(t, FakeCameraPermission(CameraPermissionStatus.granted), feeds);
    await t.tap(find.byKey(const ValueKey('cam-flash')));
    await t.pump();
    expect(feeds.last.torch, isTrue);
    await t.tap(find.byKey(const ValueKey('cam-pause')));
    await t.pump();
    expect(feeds.last.previewPaused, isTrue);
    expect(find.bySemanticsLabel('Resume'), findsOneWidget);
  });
}
