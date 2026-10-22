import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
    expect(find.byKey(const ValueKey('ocr-debug-boxes')), findsOneWidget, reason: '디버그 빌드는 줄 테두리를 그린다');
  });

  testWidgets('번역 모델이 없으면 배너, Download를 누르면 받고 배너가 사라진다(FR-MT-02·03)', (t) async {
    final mt = TableTranslator();
    await t.pumpWidget(testApp(overrides: testOverrides(cameraFeeds: feeds, translator: mt)));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pump(const Duration(milliseconds: 600));
    await t.tap(_tab('CAMERA'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Download translation (≈50 MB)'), findsOneWidget);

    await t.tap(find.text('Download'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Download translation (≈50 MB)'), findsNothing);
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
    expect(find.text('Download translation (≈50 MB)'), findsNothing);
  });
}
