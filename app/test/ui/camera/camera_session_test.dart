import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/ui/camera/camera_session.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../../../packages/ganpan_core/test/builders/builders.dart';
import '../../../../packages/ganpan_core/test/fakes/fakes.dart';
import '../../support/camera_fakes.dart';

void main() {
  late FakeCameraFeeds feeds;
  late FakeRecognizers ocr;
  late TableTranslator mt;
  setUp(() {
    feeds = FakeCameraFeeds();
    ocr = FakeRecognizers();
    mt = TableTranslator(table: {('세탁소', 'en'): 'Laundry'});
  });

  CameraSession session(FakeCameraPermission p) => CameraSession(
        permission: p,
        feeds: feeds.call,
        recognizers: ocr.call,
        resolve: ResolveSignText(LocalDictionaryResolver(InMemoryDictionary(entries: [
          SignEntryBuilder()
              .id('yakguk')
              .keyword('약국')
              .category('medical')
              .translations(const {'en': Translation(label: 'Pharmacy', meaning: '-', sentence: '-')})
              .build(),
        ]))),
        translator: mt,
        translate: TranslateLine(mt),
        ensureModel: EnsureTranslationModel(mt),
      );

  /// 같은 글자를 0.42초 간격으로 [n]번 보여준다(안정까지).
  // 기계 번역 판은 같은 글자가 세 번 읽혀야 뜬다(CameraOverlayModel.machineSupport)
  Future<void> show(String text, {int n = 3}) async {
    for (var i = 0; i < n; i++) {
      feeds.last.push(text);
      await pumpEventQueue();
      if (i < n - 1) await Future<void>.delayed(const Duration(milliseconds: 420));
    }
    await pumpEventQueue();
  }

  test('권한이 있으면 activate 한 번으로 카메라가 켜진다', () async {
    final s = session(FakeCameraPermission(CameraPermissionStatus.granted));
    await s.activate();
    expect(s.phase, CameraPhase.running);
    expect(s.feed, isNotNull);
    expect(feeds.log, ['open']);
  });

  test('권한이 없으면 설명 화면 단계에서 멈추고 카메라를 열지 않는다(FR-CAM-01)', () async {
    final p = FakeCameraPermission(CameraPermissionStatus.denied);
    final s = session(p);
    await s.activate();
    expect(s.phase, CameraPhase.permissionNeeded);
    expect(s.deniedThisRun, isFalse);
    expect(p.requests, 0);
    expect(feeds.created, 0);
  });

  test('설명 화면에서 허용하면 카메라가 켜진다', () async {
    final p = FakeCameraPermission(CameraPermissionStatus.denied, onRequest: CameraPermissionStatus.granted);
    final s = session(p);
    await s.activate();
    await s.requestPermission();
    expect(s.phase, CameraPhase.running);
    expect(p.requests, 1);
  });

  test('거부하면 설명 화면으로 돌아오고 거부 이력이 남는다(AC-13)', () async {
    final s = session(FakeCameraPermission(CameraPermissionStatus.denied));
    await s.activate();
    await s.requestPermission();
    expect(s.phase, CameraPhase.permissionNeeded);
    expect(s.deniedThisRun, isTrue);
    expect(s.permissionStatus, CameraPermissionStatus.denied);
    expect(feeds.created, 0);
  });

  test('영구 거부면 상태가 permanentlyDenied로 보인다', () async {
    final s = session(FakeCameraPermission(CameraPermissionStatus.permanentlyDenied));
    await s.activate();
    expect(s.phase, CameraPhase.permissionNeeded);
    expect(s.permissionStatus, CameraPermissionStatus.permanentlyDenied);
  });

  test('설정에서 권한을 켜고 돌아오면(다시 activate) 카메라가 켜진다', () async {
    final p = FakeCameraPermission(CameraPermissionStatus.permanentlyDenied);
    final s = session(p);
    await s.activate();
    await s.openSettings();
    expect(p.settingsOpened, 1);
    p.current = CameraPermissionStatus.granted;
    await s.activate();
    expect(s.phase, CameraPhase.running);
  });

  test('권한 창이 떠 있는 동안 생명주기 변화는 무시한다', () async {
    final p = FakeCameraPermission(CameraPermissionStatus.denied, onRequest: CameraPermissionStatus.granted);
    final s = session(p);
    await s.activate();
    final req = s.requestPermission();
    expect(s.phase, CameraPhase.requesting);
    await s.deactivate();
    await s.activate();
    await req;
    expect(s.phase, CameraPhase.running);
    expect(feeds.created, 1);
  });

  test('deactivate하면 카메라를 닫고, 다시 activate하면 새 피드로 연다', () async {
    final s = session(FakeCameraPermission(CameraPermissionStatus.granted));
    await s.activate();
    await s.deactivate();
    expect(s.phase, CameraPhase.off);
    expect(s.feed, isNull);
    await s.activate();
    expect(s.phase, CameraPhase.running);
    expect(feeds.log, ['open', 'close', 'open']);
    expect(feeds.created, 2);
  });

  test('여는 도중 deactivate되면 다 열린 뒤 바로 닫고 off로 남는다', () async {
    final s = session(FakeCameraPermission(CameraPermissionStatus.granted));
    final gate = feeds.gateNext = Completer<void>();
    final opening = s.activate();
    await pumpEventQueue();
    expect(s.phase, CameraPhase.initializing);
    await s.deactivate();
    gate.complete();
    await opening;
    expect(s.phase, CameraPhase.off);
    expect(feeds.log, ['open', 'close']);
  });

  test('열기에 실패하면 error, Retry로 다시 연다(설계서 8장)', () async {
    final s = session(FakeCameraPermission(CameraPermissionStatus.granted));
    feeds.failNext = true;
    await s.activate();
    expect(s.phase, CameraPhase.error);
    expect(feeds.log, ['open', 'close']);
    await s.activate();
    expect(s.phase, CameraPhase.error, reason: 'error에서는 Retry로만 다시 연다');
    await s.retry();
    expect(s.phase, CameraPhase.running);
  });

  test('dispose하면 열린 카메라를 닫는다', () async {
    final s = session(FakeCameraPermission(CameraPermissionStatus.granted));
    await s.activate();
    s.dispose();
    await pumpEventQueue();
    expect(feeds.log, ['open', 'close']);
  });

  group('글자 인식(D27)', () {
    test('켜지면 프레임을 인식해 판 상태(overlay)에 넣는다', () async {
      final s = session(FakeCameraPermission(CameraPermissionStatus.granted));
      await s.activate();
      expect(feeds.last.streaming, isTrue);
      feeds.last.push('약국');
      await pumpEventQueue();
      expect(s.overlay.value!.tracks.single.text, '약국');
      expect(s.overlay.value!.imageSize, const ImageSize(720, 1280));
    });

    test('끄면 프레임 구독을 끊고 인식기·번역기·카메라를 닫는다. 다시 켜면 새 인식기와 빈 판 상태', () async {
      final s = session(FakeCameraPermission(CameraPermissionStatus.granted));
      await s.activate();
      feeds.last.push('약국');
      await pumpEventQueue();
      final first = feeds.last;
      await s.deactivate();
      expect(first.streaming, isFalse);
      expect(ocr.last.closed, isTrue);
      expect(mt.closed, 1);
      expect(feeds.log, ['open', 'close']);
      expect(s.overlay.value, isNull);

      await s.activate();
      expect(ocr.made, hasLength(2));
      expect(s.overlay.value!.tracks, isEmpty);
    });

    test('같은 줄이 0.4초 이어지면 추적 중인 줄이 안정으로 바뀐다(D29)', () async {
      final s = session(FakeCameraPermission(CameraPermissionStatus.granted));
      await s.activate();
      feeds.last.push('약국');
      await pumpEventQueue();
      expect(s.overlay.value!.tracks.single.stable, isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 420));
      feeds.last.push('약국');
      await pumpEventQueue();
      expect(s.overlay.value!.tracks.single.stable, isTrue);
    });

    test('안정되면 사전으로 풀이해 판을 정하고, 잃으면 지운다(D30)', () async {
      final s = session(FakeCameraPermission(CameraPermissionStatus.granted));
      await s.activate();
      await show('약국');
      final m = s.overlay.value!;
      final yak = m.tracks.single;
      expect(m.resolutions[yak.id]!.entry.id, 'yakguk');
      expect(m.planFor(yak), isA<TextPlate>().having((p) => p.text, 'text', 'Pharmacy'));

      // 1.5초 넘게 안 보이면 판은 숨기고, 2.5초가 지나야 줄(과 풀이)을 지운다(노트8 OCR 간격, 10/27)
      await Future<void>.delayed(const Duration(milliseconds: 1600));
      feeds.last.push('세탁소');
      await pumpEventQueue();
      expect(m.planFor(m.tracks.firstWhere((t) => t.id == yak.id)), isA<NoPlate>());
      await Future<void>.delayed(const Duration(milliseconds: 1000));
      feeds.last.push('세탁소');
      await pumpEventQueue();
      expect(m.resolutions.containsKey(yak.id), isFalse);
    });

    test('모델 없음 → 배너 상태 missing, 사전에 없는 줄은 덮지 않음(FR-MT-03)', () async {
      final s = session(FakeCameraPermission(CameraPermissionStatus.granted));
      await s.activate();
      await pumpEventQueue();
      expect(s.modelState.value, ModelState.missing);
      await show('세탁소');
      final m = s.overlay.value!;
      expect(m.planFor(m.tracks.single), isA<NoPlate>());
      expect(mt.calls, isEmpty, reason: '모델이 없으면 번역을 부르지 않는다');
    });

    test('모델을 받으면 이미 안정된 줄도 번역해 판을 만든다(D31)', () async {
      final s = session(FakeCameraPermission(CameraPermissionStatus.granted));
      await s.activate();
      await show('세탁소');
      await s.downloadModel();
      await pumpEventQueue();
      expect(s.modelState.value, ModelState.ready);
      final m = s.overlay.value!;
      expect(m.planFor(m.tracks.single), isA<TextPlate>().having((p) => p.text, 'text', 'Laundry'));
    });

    test('모델이 있으면 안정 때 바로 번역, 사전 정확 일치는 번역하지 않는다', () async {
      await mt.download('en');
      final s = session(FakeCameraPermission(CameraPermissionStatus.granted));
      await s.activate();
      await pumpEventQueue();
      expect(s.modelState.value, ModelState.ready);
      await show('약국');
      expect(mt.calls, isEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      await show('세탁소');
      expect(mt.calls, ['세탁소']);
    });

    test('한글 없는 줄은 번역하지 않는다', () async {
      await mt.download('en');
      final s = session(FakeCameraPermission(CameraPermissionStatus.granted));
      await s.activate();
      await pumpEventQueue();
      await show('Shell');
      expect(mt.calls, isEmpty);
    });

    test('다운로드 실패면 missing으로 돌아온다(카메라는 계속)', () async {
      mt.failDownload = true;
      final s = session(FakeCameraPermission(CameraPermissionStatus.granted));
      await s.activate();
      await s.downloadModel();
      expect(s.modelState.value, ModelState.missing);
      expect(s.phase, CameraPhase.running);
    });

    test('lang이 zh면 zh로 번역한다', () async {
      await mt.download('zh');
      final s = session(FakeCameraPermission(CameraPermissionStatus.granted))..lang = 'zh';
      await s.activate();
      await pumpEventQueue();
      await show('세탁소');
      final m = s.overlay.value!;
      expect(m.planFor(m.tracks.single), isA<TextPlate>().having((p) => p.text, 'text', '[zh] 세탁소'));
    });

    test('OCR이 연속 10회 실패하면 error, 카메라를 닫는다(설계서 8장)', () async {
      ocr.failing = true;
      final s = session(FakeCameraPermission(CameraPermissionStatus.granted));
      await s.activate();
      for (var i = 0; i < 10; i++) {
        feeds.last.push('x$i');
        await Future<void>.delayed(const Duration(milliseconds: 160));
      }
      await pumpEventQueue();
      expect(s.phase, CameraPhase.error);
      expect(feeds.log, ['open', 'close']);
      expect(ocr.last.closed, isTrue);
    });
  });

  group('플래시·일시정지·대기(D36)', () {
    test('일시정지: 프리뷰를 멈추고 새 프레임은 처리하지 않으며, 보이던 줄은 기다리지 않고 덮는다(FR-CAM-07)', () async {
      final s = session(FakeCameraPermission(CameraPermissionStatus.granted));
      await s.activate();
      feeds.last.push('약국');
      await pumpEventQueue();
      expect(s.overlay.value!.tracks.single.stable, isFalse);

      await s.togglePause();
      await pumpEventQueue();
      expect(s.paused.value, isTrue);
      expect(feeds.last.previewPaused, isTrue);
      final m = s.overlay.value!;
      expect(m.tracks.single.stable, isTrue, reason: '0.4초를 기다리지 않음');
      expect(m.planFor(m.tracks.single), isA<TextPlate>());

      final seen = ocr.last.seen.length;
      feeds.last.push('세탁소');
      await pumpEventQueue();
      expect(ocr.last.seen.length, seen, reason: '멈춘 동안은 인식하지 않음');

      await s.togglePause();
      expect(s.paused.value, isFalse);
      expect(feeds.last.previewPaused, isFalse);
    });

    test('손전등 토글, 지원하지 않으면 꺼진 채', () async {
      final s = session(FakeCameraPermission(CameraPermissionStatus.granted));
      await s.activate();
      await s.toggleTorch();
      expect((s.torch.value, feeds.last.torch), (true, true));
      await s.toggleTorch();
      expect(s.torch.value, isFalse);
      feeds.last.torchSupported = false;
      await s.toggleTorch();
      expect(s.torch.value, isFalse);
    });

    test('대기: 카메라를 닫고 idle, 다시 activate하면 켜진다. 끌 때 일시정지·손전등은 꺼진다', () async {
      final s = session(FakeCameraPermission(CameraPermissionStatus.granted));
      await s.activate();
      await s.toggleTorch();
      await s.togglePause();
      await s.goIdle();
      expect(s.phase, CameraPhase.idle);
      expect(feeds.log, ['open', 'close']);
      expect((s.paused.value, s.torch.value), (false, false));

      await s.activate();
      expect(s.phase, CameraPhase.running);
      expect(feeds.created, 2);
    });

    test('대기 중 다른 탭으로 가면 off', () async {
      final s = session(FakeCameraPermission(CameraPermissionStatus.granted));
      await s.activate();
      await s.goIdle();
      await s.deactivate();
      expect(s.phase, CameraPhase.off);
    });
  });
}
