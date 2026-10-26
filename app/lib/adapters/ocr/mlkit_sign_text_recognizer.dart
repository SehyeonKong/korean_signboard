import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:ganpan_core/ganpan_core.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../ui/common/perf_log.dart';
import '../camera/camera_adapters.dart';
import '../images/cropper.dart';

/// ML Kit 한국어 글자 인식(설계서 6.1). 블록이 아닌 줄(TextLine) 단위로 내보낸다.
/// 마지막으로 처리한 프레임 1장을 들고 있다가 판 색 표본(6.10)과 덱 추가용 사진(6.2)을 내준다.
final class MlKitSignTextRecognizer implements SignTextRecognizer<Object>, PlateColorSampler, SignPhotoCapture {
  MlKitSignTextRecognizer() : _ocr = TextRecognizer(script: TextRecognitionScript.korean);

  final TextRecognizer _ocr;
  (Nv21Image, int)? _last;

  @override
  List<List<Rgb>> ringsAt(Quad quad) {
    final last = _last;
    return last == null ? const [] : RingSampler.sample(last.$1, quad, rotation: last.$2);
  }

  @override
  Future<CroppedPhoto?> capture(NormRect box) async {
    final last = _last;
    return last == null ? null : Cropper.crop(last.$1, last.$2, box);
  }

  @override
  Future<FrameResult> recognize(Object frame, Duration timestamp) async {
    final f = frame as CameraFrame;
    final image = f.image;
    final rotation = ocrRotation(sensorOrientation: f.sensorOrientation, deviceRotation: f.deviceRotation);
    final plane = image.planes.first;
    final input = InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: InputImageRotationValue.fromRawValue(rotation)!,
        format: InputImageFormat.nv21,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
    final sw = Stopwatch()..start();
    final text = await _ocr.processImage(input);
    _last = (Nv21Image(plane.bytes, image.width, image.height), rotation);
    // ML Kit 꼭짓점은 회전 전 프레임 좌표라(노트8 실측) 세운 좌표로 돌린 뒤 회전 후 크기로 나눈다.
    final raw = ImageSize(image.width, image.height);
    final upright = uprightSize(image.width, image.height, rotation);
    final lines = [
      for (final block in text.blocks)
        for (final line in block.lines)
          if (line.cornerPoints.length == 4)
            RecognizedLine(
              line.text,
              Quad.fromPixels([for (final p in line.cornerPoints) toUpright((p.x, p.y), raw, rotation)], upright),
              confidence: line.confidence,
            ),
    ];
    if (kPerfLog) {
      debugPrint('[ocr] ${sw.elapsedMilliseconds}ms ${image.width}x${image.height} rot$rotation '
          '${lines.length} lines${lines.isEmpty ? '' : ': ${lines.map((l) => '"${l.text}"@${_fmt(l.box)}').join(', ')}'}');
    }
    return FrameResult(timestamp, lines, upright);
  }

  static String _fmt(NormRect r) =>
      '(${r.x.toStringAsFixed(2)},${r.y.toStringAsFixed(2)} ${r.w.toStringAsFixed(2)}x${r.h.toStringAsFixed(2)})';

  @override
  Future<void> close() => _ocr.close();
}
