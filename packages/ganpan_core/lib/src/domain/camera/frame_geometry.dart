import 'recognized_line.dart';

/// OCR에 넘길 회전 각도(설계서 6.1, ML Kit 안내의 Android 식).
/// [deviceRotation]은 기기를 돌린 각도(세로 0, 가로 왼쪽 90, 거꾸로 180, 가로 오른쪽 270).
int ocrRotation({required int sensorOrientation, required int deviceRotation, bool frontCamera = false}) {
  for (final (name, v) in [('sensorOrientation', sensorOrientation), ('deviceRotation', deviceRotation)]) {
    if (v % 90 != 0) throw ArgumentError.value(v, name, '90의 배수');
  }
  return frontCamera
      ? (sensorOrientation + deviceRotation) % 360
      : (sensorOrientation - deviceRotation + 360) % 360;
}

/// [rotation]만큼 돌려 세운 뒤의 크기. 90°·270°면 가로·세로가 바뀐다.
ImageSize uprightSize(int width, int height, int rotation) =>
    rotation % 180 == 0 ? ImageSize(width, height) : ImageSize(height, width);
