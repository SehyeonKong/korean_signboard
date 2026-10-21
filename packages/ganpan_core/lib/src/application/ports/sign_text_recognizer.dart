import '../../domain/camera/recognized_line.dart';

/// 간판 글자 인식(설계서 4). [F]는 어댑터의 프레임 형식(앱은 카메라 프레임).
abstract interface class SignTextRecognizer<F> {
  /// [timestamp]는 그대로 [FrameResult.timestamp]가 된다.
  Future<FrameResult> recognize(F frame, Duration timestamp);

  Future<void> close();
}
