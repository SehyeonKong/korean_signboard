import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ganpan_core/ganpan_core.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

import '../../ui/camera/camera_feed.dart';

/// `permission_handler`로 CAMERA 권한을 다룬다.
final class PluginCameraPermission implements CameraPermission {
  const PluginCameraPermission();

  @override
  Future<CameraPermissionStatus> status() async => _map(await ph.Permission.camera.status);

  @override
  Future<CameraPermissionStatus> request() async => _map(await ph.Permission.camera.request());

  @override
  Future<bool> openSettings() => ph.openAppSettings();

  static CameraPermissionStatus _map(ph.PermissionStatus s) => switch (s) {
        ph.PermissionStatus.granted => CameraPermissionStatus.granted,
        ph.PermissionStatus.denied => CameraPermissionStatus.denied,
        ph.PermissionStatus.permanentlyDenied ||
        ph.PermissionStatus.restricted ||
        ph.PermissionStatus.limited ||
        ph.PermissionStatus.provisional =>
          CameraPermissionStatus.permanentlyDenied,
      };
}

/// 카메라 프레임 하나와 OCR 회전 계산에 필요한 정보.
final class CameraFrame {
  const CameraFrame(this.image, {required this.sensorOrientation, required this.deviceRotation});

  /// NV21 한 평면(camerax는 nv21을 요청하면 평면 하나로 합쳐 준다).
  final CameraImage image;
  final int sensorOrientation;

  /// 기기를 돌린 각도(세로 0, 가로 왼쪽 90, 거꾸로 180, 가로 오른쪽 270).
  final int deviceRotation;
}

/// `camera` 패키지 후면 카메라(설계서 6.1): high(약 1280×720), NV21, 소리 없음.
final class PluginCameraFeed implements CameraFeed {
  CameraController? _controller;

  @override
  Future<void> open() async {
    final cameras = await availableCameras();
    final back = cameras.where((c) => c.lensDirection == CameraLensDirection.back).firstOrNull ??
        (throw CameraException('noBackCamera', 'No back camera'));
    final c = CameraController(
      back,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.nv21,
    );
    _controller = c;
    await c.initialize();
  }

  @override
  Widget preview() {
    final c = _controller!;
    // previewSize는 센서 기준(가로가 김). 세로 화면이라 가로·세로를 바꿔 cover로 채운다.
    final size = c.value.previewSize!;
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(width: size.height, height: size.width, child: CameraPreview(c)),
      ),
    );
  }

  @override
  Stream<Object> get frames {
    final c = _controller!;
    late final StreamController<CameraFrame> out;
    out = StreamController<CameraFrame>(
      onListen: () => c.startImageStream((image) {
        if (out.isClosed) return;
        out.add(CameraFrame(
          image,
          sensorOrientation: c.description.sensorOrientation,
          deviceRotation: _deviceRotation[c.value.deviceOrientation]!,
        ));
      }),
      onCancel: () async {
        await out.close();
        if (c.value.isStreamingImages) await c.stopImageStream();
      },
    );
    return out.stream;
  }

  static const _deviceRotation = {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  @override
  Future<bool> setTorch(bool on) async {
    final c = _controller;
    if (c == null) return false;
    try {
      await c.setFlashMode(on ? FlashMode.torch : FlashMode.off);
      return true;
    } on CameraException {
      return false;
    }
  }

  @override
  Future<void> pausePreview() async => _controller?.pausePreview();

  @override
  Future<void> resumePreview() async => _controller?.resumePreview();

  @override
  Future<void> close() async {
    final c = _controller;
    _controller = null;
    await c?.dispose();
  }
}
