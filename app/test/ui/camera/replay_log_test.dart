// 노트8 logcat([ocr]·[mt] 줄, GANPAN_PERF 빌드)을 그대로 모델에 넣어 판이 언제 어떻게 보였는지 시간순으로 찍는다.
// 카메라 판 문제 재현용: REPLAY_LOG=<logcat 파일> flutter test test/ui/camera/replay_log_test.dart
// (사전은 한솥 한 항목, 번역은 기록의 [mt] 결과. 파일을 안 주면 건너뛴다.)
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/ui/camera/camera_overlay_model.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../../../packages/ganpan_core/test/builders/builders.dart';
import '../../../../packages/ganpan_core/test/fakes/fakes.dart';

void main() {
  final path = Platform.environment['REPLAY_LOG'];
  test('replay', skip: path == null ? 'REPLAY_LOG 없음' : null, () async {
    final log = File(path!).readAsLinesSync();
    final ocr = RegExp(r'^\d\d-\d\d (\d\d):(\d\d):(\d\d)\.(\d\d\d).*\[ocr\] \d+ms \S+ \S+ \d+ lines(?:: (.*))?$');
    final item = RegExp(r'"([^"]*)"@\(([\d.]+),([\d.]+) ([\d.]+)x([\d.]+)\)');
    final mtLine = RegExp(r'\[mt\] #\d+ \d+ms "(.*)" → "(.*)"$');
    final table = <(String, String), String>{};
    for (final l in log) {
      final m = mtLine.firstMatch(l);
      if (m != null) table[(m[1]!, 'en')] = m[2]!;
    }
    final model = CameraOverlayModel(
      resolve: ResolveSignText(LocalDictionaryResolver(InMemoryDictionary(entries: [
        SignEntryBuilder().id('hansot').keyword('한솥').matchType(MatchType.brand)
            .translations(const {'en': Translation(label: 'Hansot', meaning: 'Lunch box chain.', sentence: 'x')}).build(),
      ]))),
      translate: TranslateLine(TableTranslator(table: table, models: {'en'})),
      lang: 'en',
      modelReady: () => true,
    );
    const image = ImageSize(720, 1280);
    final view = ViewMapping.cover(image, 411, 846);
    var t0 = -1;
    final shown = <int>{};
    String? last;
    for (final l in log) {
      final m = ocr.firstMatch(l);
      if (m == null) continue;
      final ms = ((int.parse(m[1]!) * 60 + int.parse(m[2]!)) * 60 + int.parse(m[3]!)) * 1000 + int.parse(m[4]!);
      if (t0 < 0) t0 = ms;
      final lines = [
        for (final i in item.allMatches(m[5] ?? ''))
          () {
            final x = double.parse(i[2]!), y = double.parse(i[3]!), w = double.parse(i[4]!), h = double.parse(i[5]!);
            return RecognizedLine(i[1]!, Quad(NormPoint(x, y), NormPoint(x + w, y), NormPoint(x + w, y + h), NormPoint(x, y + h)));
          }(),
      ];
      model.onFrame(FrameResult(Duration(milliseconds: ms - t0), lines, image));
      await pumpEventQueue();
      final cands = <PickCandidate>[];
      final plans = <int, String>{};
      for (final t in model.tracks) {
        final p = model.planFor(t);
        if (p is! TextPlate) continue;
        plans[t.id] = '${p.text}${p.source == PlateSource.machine ? ' (MT)' : ''}';
        cands.add(PickCandidate(t.id, model.rawFor(t), t.quad, matched: model.resolutions[t.id] != null));
      }
      final picked = LinePicker.pick(cands, view, keep: shown);
      shown
        ..clear()
        ..addAll(picked.map((c) => c.id));
      final desc = [
        for (final c in picked)
          '#${c.id} "${plans[c.id]}" @(${c.quad.bounds.x.toStringAsFixed(2)},${c.quad.bounds.y.toStringAsFixed(2)} ${c.quad.bounds.w.toStringAsFixed(2)}x${c.quad.bounds.h.toStringAsFixed(2)})'
      ].join('  |  ');
      final key = [for (final c in picked) '${c.id}:${plans[c.id]}'].join(',');
      final mark = key != last ? '*' : ' ';
      // ignore: avoid_print
      print('$mark ${(ms - t0).toString().padLeft(6)}ms  ${desc.isEmpty ? '(판 없음)' : desc}');
      last = key;
    }
  });
}
