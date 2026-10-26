import 'dart:async';

import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

/// 프레임(문자열)을 받아 기록하고, [gate]가 있으면 끝날 때까지 기다린다.
final class FakeRecognizer implements SignTextRecognizer<String> {
  final seen = <String>[];
  Completer<void>? gate;
  bool throwOn = false;
  bool closed = false;

  @override
  Future<FrameResult> recognize(String frame, Duration timestamp) async {
    seen.add(frame);
    if (gate != null) await gate!.future;
    if (throwOn) throw StateError('ocr');
    return FrameResult(timestamp, [
      RecognizedLine(frame, Quad.fromPixels([(0, 0), (10, 0), (10, 5), (0, 5)], const ImageSize(10, 10))),
    ], const ImageSize(10, 10));
  }

  @override
  Future<void> close() async => closed = true;
}

void main() {
  late StreamController<String> frames;
  late FakeRecognizer ocr;
  late Duration now;
  late RecognizeFrames<String> loop;

  setUp(() {
    frames = StreamController<String>();
    ocr = FakeRecognizer();
    now = Duration.zero;
    loop = RecognizeFrames(frames.stream, ocr, elapsed: () => now);
  });

  tearDown(() => loop.stop());

  test('프레임을 인식해 결과를 낸다', () async {
    final results = <FrameResult>[];
    loop.results.listen(results.add);
    loop.start();
    frames.add('약국');
    await pumpEventQueue();
    expect(results.single.lines.single.text, '약국');
    expect(results.single.timestamp, Duration.zero);
  });

  test('처리 중에 온 프레임과 150ms 안에 온 프레임은 버린다(백프레셔)', () async {
    loop.start();
    ocr.gate = Completer<void>();
    frames.add('a');
    await pumpEventQueue();
    now = const Duration(milliseconds: 200);
    frames.add('b'); // 처리 중 → 버림
    await pumpEventQueue();
    ocr.gate!.complete();
    ocr.gate = null;
    await pumpEventQueue();
    now = const Duration(milliseconds: 300);
    frames.add('c'); // 200ms 전에 시작한 a 기준 300ms → 처리
    await pumpEventQueue();
    now = const Duration(milliseconds: 400);
    frames.add('d'); // c 시작 후 100ms → 버림
    await pumpEventQueue();
    expect(ocr.seen, ['a', 'c']);
    expect(loop.stats.dropped, 2);
    expect(loop.stats.processed, 2);
  });

  test('한 프레임이 실패해도 계속하고, 연속 10회 실패하면 failures로 알린다(설계서 8장)', () async {
    final failed = <int>[];
    loop.failures.listen(failed.add);
    loop.start();
    ocr.throwOn = true;
    for (var i = 0; i < 10; i++) {
      now = Duration(milliseconds: i * 200);
      frames.add('x$i');
      await pumpEventQueue();
    }
    expect(ocr.seen, hasLength(10));
    expect(failed, [10]);

    ocr.throwOn = false;
    now = const Duration(seconds: 5);
    frames.add('ok');
    await pumpEventQueue();
    expect(loop.stats.consecutiveFailures, 0);
  });

  test('stop하면 프레임 구독을 끊고 인식기를 닫는다', () async {
    loop.start();
    await loop.stop();
    expect(frames.hasListener, isFalse);
    expect(ocr.closed, isTrue);
  });

  test('stop 뒤에 끝난 인식 결과는 내지 않는다', () async {
    final results = <FrameResult>[];
    loop.results.listen(results.add);
    loop.start();
    ocr.gate = Completer<void>();
    frames.add('늦음');
    await pumpEventQueue();
    final stopping = loop.stop();
    ocr.gate!.complete();
    await stopping;
    await pumpEventQueue();
    expect(results, isEmpty);
  });

  test('pause 동안 들어온 프레임은 처리하지 않고, resume 뒤 다시 처리한다', () async {
    final results = <FrameResult>[];
    loop.results.listen(results.add);
    loop.start();
    loop.pause();
    frames.add('멈춤');
    await pumpEventQueue();
    expect(ocr.seen, isEmpty);
    expect(loop.paused, isTrue);
    loop.resume();
    now = const Duration(seconds: 1);
    frames.add('다시');
    await pumpEventQueue();
    expect(ocr.seen, ['다시']);
  });
}
