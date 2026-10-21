import 'package:flutter/widgets.dart';

/// 카메라 프리뷰 공급원(설계서 7.4). 프리뷰가 위젯이라 core가 아닌 앱 UI 쪽 포트로 둔다.
/// 한 인스턴스는 한 번만 연다. 다시 켤 때는 팩토리로 새로 만든다(생명주기: dispose 후 재초기화).
abstract interface class CameraFeed {
  /// 후면 카메라를 연다. 실패하면 예외.
  Future<void> open();

  /// 화면을 꽉 채우는(cover) 프리뷰. [open]이 끝난 뒤에만 부른다.
  Widget preview();

  Future<void> close();
}

typedef CameraFeedFactory = CameraFeed Function();
