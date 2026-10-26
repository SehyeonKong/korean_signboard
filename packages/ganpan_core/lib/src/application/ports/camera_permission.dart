/// 카메라 권한 상태(PRD FR-CAM-01). `restricted`·`limited`는 어댑터가 [permanentlyDenied]로 바꾼다.
enum CameraPermissionStatus { granted, denied, permanentlyDenied }

/// 카메라 권한(설계서 7.4). 앱은 CAMERA 하나만 요청한다(REL-07).
abstract interface class CameraPermission {
  Future<CameraPermissionStatus> status();

  /// 시스템 권한 창을 띄운다. 이미 영구 거부면 창 없이 바로 돌아온다.
  Future<CameraPermissionStatus> request();

  /// 앱 설정 화면을 연다. 열지 못하면 false.
  Future<bool> openSettings();
}
