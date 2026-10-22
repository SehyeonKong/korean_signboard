import 'package:ganpan_content/ganpan_content.dart';
import 'package:test/test.dart';

import '../../../packages/ganpan_core/test/builders/builders.dart';

void main() {
  group('parseEvalCsv', () {
    test('머리줄, 따옴표 안 쉼표·큰따옴표, 빈 줄·주석, -는 오탐 검사', () {
      final cases = parseEvalCsv('raw,expected,source\n'
          '행복분식,bunsik,synthetic\n'
          '\n'
          '# 주석\n'
          '"분식, 김밥",bunsik,"OCR ""노트8"""\n'
          '한국예술학교,-,ocr-note8\n');
      expect(cases.map((c) => (c.line, c.raw, c.expected, c.source)), [
        (2, '행복분식', 'bunsik', 'synthetic'),
        (5, '분식, 김밥', 'bunsik', 'OCR "노트8"'),
        (6, '한국예술학교', null, 'ocr-note8'),
      ]);
    });

    test('머리줄이 다르거나 칸이 모자라면 FormatException', () {
      expect(() => parseEvalCsv('text,id\n'), throwsFormatException);
      expect(() => parseEvalCsv('raw,expected,source\n분식,bunsik\n'), throwsFormatException);
      expect(() => parseEvalCsv('raw,expected,source\n분식,,x\n'), throwsFormatException);
    });
  });

  group('evaluate', () {
    final entries = [
      SignEntryBuilder().id('bunsik').keyword('분식').build(),
      SignEntryBuilder().id('yakguk').keyword('약국').category('medical').build(),
    ];
    EvalCase c(String raw, String? exp) => EvalCase(line: 2, raw: raw, expected: exp, source: 't');

    test('기대 항목에 맞으면 정답, 다른 항목·안 맞음은 실패, 오탐 검사는 안 맞아야 정답', () {
      final r = evaluate(entries, [c('행복분식', 'bunsik'), c('온누리약국', 'bunsik'), c('세탁소', 'bunsik'), c('수수국수', null), c('약국', null)]);
      expect(r.total, 5);
      expect(r.correct, 2);
      expect(r.rate, 0.4);
      expect(r.failures.map((f) => (f.c.raw, f.got)), [('온누리약국', 'yakguk'), ('세탁소', null), ('약국', 'yakguk')]);
    });
  });

  test('기준선: 같거나 높으면 통과, 넷째 자리 반올림', () {
    const b = Baseline(rate: 0.8125, total: 16, updated: '2026-10-22');
    EvalReport r(int fail) =>
        EvalReport(16, List.generate(fail, (_) => const EvalFailure(EvalCase(line: 2, raw: 'x', expected: 'y', source: 't'), null)));
    expect(b.passes(r(3)), isTrue);
    expect(b.passes(r(4)), isFalse);
    expect(Baseline.fromJson(b.toJson()).rate, 0.8125);
  });
}
