import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:ganpan/ui/camera/camera_feed.dart';
import 'package:ganpan_core/ganpan_core.dart';

/// 열고 닫은 기록을 남기는 가짜 피드. [gate]를 주면 open이 그 Future를 기다린다.
/// 프레임은 [push]로 흘려보낸다(구독 중일 때만 전달).
final class FakeCameraFeed implements CameraFeed {
  FakeCameraFeed(this.log, {this.fail = false, this.gate});

  final List<String> log;
  final bool fail;
  final Future<void>? gate;
  final _frames = StreamController<Object>.broadcast(sync: true);

  bool get streaming => _frames.hasListener;

  void push(Object frame) => _frames.add(frame);

  @override
  Future<void> open() async {
    log.add('open');
    if (gate != null) await gate;
    if (fail) throw StateError('no camera');
  }

  @override
  Widget preview() => const SizedBox.expand(key: ValueKey('fake-preview'));

  @override
  Stream<Object> get frames => _frames.stream;

  bool torchSupported = true;
  bool torch = false;
  bool previewPaused = false;

  @override
  Future<bool> setTorch(bool on) async {
    if (!torchSupported) return false;
    torch = on;
    return true;
  }

  @override
  Future<void> pausePreview() async => previewPaused = true;

  @override
  Future<void> resumePreview() async => previewPaused = false;

  @override
  Future<void> close() async => log.add('close');
}

/// 팩토리가 만든 피드마다 같은 [log]에 기록한다. [failNext]·[gateNext]는 다음 피드 하나에만 적용.
final class FakeCameraFeeds {
  final log = <String>[];
  final feeds = <FakeCameraFeed>[];
  bool failNext = false;
  Completer<void>? gateNext;

  int get created => feeds.length;
  FakeCameraFeed get last => feeds.last;

  CameraFeed call() {
    final feed = FakeCameraFeed(log, fail: failNext, gate: gateNext?.future);
    feeds.add(feed);
    failNext = false;
    gateNext = null;
    return feed;
  }
}

/// 프레임(문자열)을 그 글자 한 줄로 읽는 가짜 인식기. [failing]이면 예외. 판 색은 늘 [ring] 한 색.
/// 사진은 3바이트 가짜 JPEG, 키워드 상자는 받은 상자 그대로.
final class FakeRecognizer implements SignTextRecognizer<Object>, PlateColorSampler, SignPhotoCapture {
  bool failing = false;
  Rgb ring = const Rgb(200, 30, 30);
  final captured = <NormRect>[];

  @override
  Future<CroppedPhoto?> capture(NormRect box) async {
    captured.add(box);
    return CroppedPhoto(Uint8List.fromList([0xFF, 0xD8, captured.length]), box);
  }

  @override
  List<List<Rgb>> ringsAt(Quad quad) => [List.filled(20, ring), List.filled(20, ring), List.filled(20, ring)];

  bool closed = false;
  final seen = <Object>[];

  @override
  Future<FrameResult> recognize(Object frame, Duration timestamp) async {
    seen.add(frame);
    if (failing) throw StateError('ocr');
    // 세운 이미지 720×1280 가운데쯤 한 줄(화면 높이 2.5%보다 크게). (글자, 꼭짓점 4개)를 넣으면 그 자리에.
    final (text, pts) = frame is (String, List<(double, double)>)
        ? frame
        : ('$frame', const [(160.0, 560.0), (560.0, 560.0), (560.0, 680.0), (160.0, 680.0)]);
    return FrameResult(timestamp, [
      RecognizedLine(text, Quad.fromPixels(pts, const ImageSize(720, 1280))),
    ], const ImageSize(720, 1280));
  }

  @override
  Future<void> close() async => closed = true;
}

/// 만든 인식기를 모두 기억한다.
final class FakeRecognizers {
  final made = <FakeRecognizer>[];
  bool failing = false;

  FakeRecognizer get last => made.last;

  SignTextRecognizer<Object> call() {
    final r = FakeRecognizer()..failing = failing;
    made.add(r);
    return r;
  }
}
