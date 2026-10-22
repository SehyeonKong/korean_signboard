import '../../domain/camera/recognized_line.dart';
import '../../domain/common/rgb.dart';

/// 간판 글자 인식(설계서 4). [F]는 어댑터의 프레임 형식(앱은 카메라 프레임).
abstract interface class SignTextRecognizer<F> {
  /// [timestamp]는 그대로 [FrameResult.timestamp]가 된다.
  Future<FrameResult> recognize(F frame, Duration timestamp);

  Future<void> close();
}

/// 마지막으로 인식한 프레임에서 판 색용 고리 표본(설계서 3.5 PlateStyle, 6.10). 인식기 어댑터가 함께 구현한다
/// (프레임을 들고 있는 쪽이라서). 고리 3개, 고리마다 최대 64색.
abstract interface class PlateColorSampler {
  List<List<Rgb>> ringsAt(Quad quad);
}
