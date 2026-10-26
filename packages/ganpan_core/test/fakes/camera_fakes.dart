import 'package:ganpan_core/ganpan_core.dart';

/// 권한 상태를 테스트가 정한다. [request]는 [onRequest] 결과(없으면 그대로)로 바뀐다.
final class FakeCameraPermission implements CameraPermission {
  FakeCameraPermission(this.current, {this.onRequest});

  CameraPermissionStatus current;
  CameraPermissionStatus? onRequest;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<CameraPermissionStatus> status() async => current;

  @override
  Future<CameraPermissionStatus> request() async {
    requests++;
    if (onRequest != null) current = onRequest!;
    return current;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}
