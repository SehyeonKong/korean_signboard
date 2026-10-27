import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/ui/camera/camera_overlay_model.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../../../packages/ganpan_core/test/builders/builders.dart';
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
    m.onFrame(frame(2000, [a, b])); // 셋째는 1.5초 넘게 안 보여 번역 순서에서 빠진다
    mt.releaseAll();
    await pumpEventQueue();
    expect(mt.calls, ['첫째가게', '둘째가게']);
  });

  group('가만히 들고 있을 때 판이 바뀌지 않는다(노트8 기록, 사용자 보고 10/27)', () {
    // 노트8 OCR은 약 0.42초마다 한 프레임
    const gap = 420;
    final sign = line('한솥', 0.3, 0.4, 0.3, 0.08);
    final misread = line('한슬', 0.3, 0.4, 0.3, 0.08);
    CameraOverlayModel model({TextTranslator? mt}) => CameraOverlayModel(
          resolve: ResolveSignText(LocalDictionaryResolver(InMemoryDictionary(entries: [
            SignEntryBuilder()
                .id('hansot')
                .keyword('한솥')
                .matchType(MatchType.brand)
                .translations(const {'en': Translation(label: 'Hansot', meaning: 'Lunch box chain.', sentence: 'One, please.')})
                .build(),
          ]))),
          translate: TranslateLine(mt ?? TableTranslator(table: {('한슬', 'en'): 'Hanseul'}, models: {'en'})),
          lang: 'en',
          modelReady: () => true,
        );
    String? shown(CameraOverlayModel m) => switch (m.planFor(m.tracks.single)) { TextPlate(:final text) => text, _ => null };

    test('사전에 맞은 줄은 사전에 없는 글자로 잘못 읽혀도 판을 바꾸지 않는다', () async {
      final m = model();
      for (var i = 0; i < 3; i++) {
        m.onFrame(frame(i * gap, [sign]));
        await pumpEventQueue();
      }
      expect(shown(m), 'Hansot');
      for (var i = 3; i < 15; i++) {
        m.onFrame(frame(i * gap, [misread]));
        await pumpEventQueue();
        expect(shown(m), 'Hansot', reason: '${i * gap}ms');
      }
    });

    test('기계 번역 줄의 글자가 바뀌면 새 번역이 올 때까지 이전 번역을 보여준다', () async {
      final mt = GatedTranslator();
      final m = model(mt: mt);
      final a = line('가나다라마', 0.3, 0.4, 0.3, 0.08), b = line('가나다라바', 0.3, 0.4, 0.3, 0.08);
      for (var i = 0; i < 3; i++) {
        m.onFrame(frame(i * gap, [a]));
        await pumpEventQueue();
      }
      mt.releaseAll();
      await pumpEventQueue();
      expect(shown(m), '[en] 가나다라마');
      for (var i = 3; i < 12; i++) {
        m.onFrame(frame(i * gap, [b]));
        await pumpEventQueue();
        expect(shown(m), isNotNull, reason: '${i * gap}ms 판이 비면 안 된다');
      }
      mt.releaseAll();
      await pumpEventQueue();
      expect(shown(m), '[en] 가나다라바');
    });

    test('잠깐(1.7초) 안 읽혔다 다시 읽히면 같은 줄이라 판이 바로 다시 나온다. 안 보이는 동안(1.5초 넘게)은 판을 숨긴다', () async {
      final m = model();
      for (var i = 0; i < 3; i++) {
        m.onFrame(frame(i * gap, [sign]));
        await pumpEventQueue();
      }
      final id = m.tracks.single.id;
      for (var i = 3; i < 7; i++) {
        m.onFrame(frame(i * gap, []));
        await pumpEventQueue();
      }
      expect(m.tracks.where((t) => t.id == id).map(m.planFor), [isA<NoPlate>()]);
      m.onFrame(frame(7 * gap, [sign]));
      await pumpEventQueue();
      expect(m.tracks.single.id, id);
      expect(shown(m), 'Hansot');
    });
    test('잘못 읽힌 줄(두 번만 그렇게 읽힘)에는 기계 번역 판을 띄우지 않고, 세 번 읽히면 띄운다', () async {
      final m = model(mt: TableTranslator(table: {('한습', 'en'): 'Hab'}, models: {'en'}));
      final odd = line('한습', 0.6, 0.7, 0.2, 0.06);
      m.onFrame(frame(0, [odd]));
      m.onFrame(frame(gap, [odd]));
      await pumpEventQueue();
      expect(shown(m), isNull, reason: '두 번 읽힘');
      m.onFrame(frame(2 * gap, [odd]));
      await pumpEventQueue();
      expect(shown(m), 'Hab');
    });

    test('세 프레임(1.26초) 놓쳐도 판을 숨기지 않는다(노트8 0.42초 간격)', () async {
      final m = model();
      for (var i = 0; i < 3; i++) {
        m.onFrame(frame(i * gap, [sign]));
        await pumpEventQueue();
      }
      for (var i = 3; i < 6; i++) {
        m.onFrame(frame(i * gap, []));
        await pumpEventQueue();
      }
      expect(shown(m), 'Hansot');
    });
  });
}
