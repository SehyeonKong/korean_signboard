import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/ui/camera/camera_overlay_model.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../../../packages/ganpan_core/test/fakes/fakes.dart';

/// 번역 요청을 기록하고, 테스트가 [release]할 때까지 붙잡아 두는 번역기.
final class GatedTranslator implements TextTranslator {
  final calls = <String>[];
  final pending = <Completer<void>>[];

  @override
  Future<ModelState> modelState(String targetLang) async => ModelState.ready;

  @override
  Future<ModelState> download(String targetLang, {bool wifiOnly = false}) async => ModelState.ready;

  @override
  Future<void> deleteModel(String targetLang) async {}

  @override
  Future<void> close() async {}

  @override
  Future<String?> translate(String ko, String targetLang) async {
    calls.add(ko);
    final c = Completer<void>();
    pending.add(c);
    await c.future;
    return '[$targetLang] $ko';
  }

  void releaseAll() {
    for (final c in [...pending]) {
      if (!c.isCompleted) c.complete();
    }
  }
}

RecognizedLine line(String text, double x, double y, double w, double h) =>
    RecognizedLine(text, Quad(NormPoint(x, y), NormPoint(x + w, y), NormPoint(x + w, y + h), NormPoint(x, y + h)));

FrameResult frame(int ms, List<RecognizedLine> lines) =>
    FrameResult(Duration(milliseconds: ms), lines, const ImageSize(720, 1280));

void main() {
  test('번역은 동시에 2줄까지, 크고 가운데인 줄부터, 덮지 않을 작은 줄은 번역하지 않는다(D37)', () async {
    final mt = GatedTranslator();
    final m = CameraOverlayModel(
      resolve: ResolveSignText(LocalDictionaryResolver(InMemoryDictionary(entries: const []))),
      translate: TranslateLine(mt),
      lang: 'en',
      modelReady: () => true,
    );
    final lines = [
      line('구석작은가게', 0.0, 0.0, 0.3, 0.03),
      line('가운데큰가게', 0.2, 0.45, 0.6, 0.08),
      line('가운데가게', 0.35, 0.35, 0.3, 0.05),
      line('아주작은글씨', 0.4, 0.6, 0.2, 0.01),
      line('아래가게', 0.3, 0.9, 0.3, 0.05),
    ];
    m.onFrame(frame(0, lines));
    m.onFrame(frame(400, lines));
    await pumpEventQueue();
    expect(mt.calls, ['가운데큰가게', '가운데가게']);

    mt.releaseAll();
    await pumpEventQueue();
    mt.releaseAll();
    await pumpEventQueue();
    mt.releaseAll();
    await pumpEventQueue();
    expect(mt.calls, ['가운데큰가게', '가운데가게', '아래가게', '구석작은가게']);
    expect(mt.calls, isNot(contains('아주작은글씨')));
    expect(m.translations.values, hasLength(4));
  });

  test('번역을 기다리는 사이 사라진 줄은 대기열에 넣지 않는다', () async {
    final mt = GatedTranslator();
    final m = CameraOverlayModel(
      resolve: ResolveSignText(LocalDictionaryResolver(InMemoryDictionary(entries: const []))),
      translate: TranslateLine(mt),
      lang: 'en',
      modelReady: () => true,
    );
    final a = line('첫째가게', 0.2, 0.4, 0.6, 0.08), b = line('둘째가게', 0.2, 0.55, 0.6, 0.08), c = line('셋째가게', 0.2, 0.7, 0.4, 0.05);
    m.onFrame(frame(0, [a, b, c]));
    m.onFrame(frame(400, [a, b, c]));
    await pumpEventQueue();
    expect(mt.calls, ['첫째가게', '둘째가게']);
    m.onFrame(frame(1500, [a, b])); // 셋째는 1초 넘게 안 보여 lost
    mt.releaseAll();
    await pumpEventQueue();
    expect(mt.calls, ['첫째가게', '둘째가게']);
  });
}
