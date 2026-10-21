import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/ui/camera/camera_session.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../../../packages/ganpan_core/test/fakes/fakes.dart';
import '../../support/camera_fakes.dart';

void main() {
  late FakeCameraFeeds feeds;
  setUp(() => feeds = FakeCameraFeeds());

  CameraSession session(FakeCameraPermission p) => CameraSession(permission: p, feeds: feeds.call);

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
}
