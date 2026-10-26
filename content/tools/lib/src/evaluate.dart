import 'package:ganpan_core/ganpan_core.dart';


/// 평가 세트 한 줄(설계서 12, PRD 9.4). [expected]가 null이면 '어떤 항목에도 맞으면 안 됨'(오탐 검사).
final class EvalCase {
  const EvalCase({required this.line, required this.raw, required this.expected, required this.source});

  /// signs.csv의 줄 번호(머리줄 = 1).
  final int line;
  final String raw;
  final String? expected;
  final String source;
}

final class EvalFailure {
  const EvalFailure(this.c, this.got);

  final EvalCase c;
  final String? got;

  @override
  String toString() => '${c.line}행 "${c.raw}": 기대 ${c.expected ?? '-'}, 결과 ${got ?? '-'}';
}

final class EvalReport {
  const EvalReport(this.total, this.failures);

  final int total;
  final List<EvalFailure> failures;

  int get correct => total - failures.length;
  double get rate => total == 0 ? 0 : correct / total;
}

/// core [SignMatcher]로 채점한다. 기대 항목과 맞으면(또는 기대가 없고 아무것도 안 맞으면) 정답.
EvalReport evaluate(List<SignEntry> entries, List<EvalCase> cases) {
  final matcher = SignMatcher.build(entries);
  final failures = <EvalFailure>[];
  for (final c in cases) {
    final got = matcher.match(c.raw)?.entry.id;
    if (got != c.expected) failures.add(EvalFailure(c, got));
  }
  return EvalReport(cases.length, failures);
}

/// signs.csv: 머리줄 `raw,expected,source`. 큰따옴표로 감싼 칸 안의 쉼표·큰따옴표("")를 허용한다.
/// expected가 `-`이면 오탐 검사. 빈 줄과 `#`로 시작하는 줄은 건너뛴다. 형식이 틀리면 FormatException.
List<EvalCase> parseEvalCsv(String text) {
  final lines = text.split(RegExp(r'\r?\n'));
  if (lines.isEmpty || _fields(lines.first).join(',') != 'raw,expected,source') {
    throw const FormatException('머리줄은 raw,expected,source');
  }
  final out = <EvalCase>[];
  for (var i = 1; i < lines.length; i++) {
    final l = lines[i];
    if (l.trim().isEmpty || l.startsWith('#')) continue;
    final f = _fields(l);
    if (f.length != 3 || f[0].trim().isEmpty || f[1].trim().isEmpty) {
      throw FormatException('${i + 1}행: 칸 3개(raw, expected, source)가 필요하다', l);
    }
    out.add(EvalCase(line: i + 1, raw: f[0], expected: f[1].trim() == '-' ? null : f[1].trim(), source: f[2].trim()));
  }
  return out;
}

List<String> _fields(String line) {
  final out = <String>[];
  final b = StringBuffer();
  var quoted = false;
  for (var i = 0; i < line.length; i++) {
    final ch = line[i];
    if (quoted) {
      if (ch == '"' && i + 1 < line.length && line[i + 1] == '"') {
        b.write('"');
        i++;
      } else if (ch == '"') {
        quoted = false;
      } else {
        b.write(ch);
      }
    } else if (ch == '"') {
      quoted = true;
    } else if (ch == ',') {
      out.add(b.toString());
      b.clear();
    } else {
      b.write(ch);
    }
  }
  out.add(b.toString());
  return out;
}

/// 기준선(content/eval/baseline.json). 성공률이 이보다 떨어지면 실패. 의도적으로 갱신할 때만 바꾼다.
final class Baseline {
  const Baseline({required this.rate, required this.total, required this.updated});

  factory Baseline.fromJson(Map<String, Object?> j) =>
      Baseline(rate: (j['rate']! as num).toDouble(), total: j['total']! as int, updated: j['updated']! as String);

  final double rate;
  final int total;
  final String updated;

  Map<String, Object?> toJson() => {'rate': rate, 'total': total, 'updated': updated};

  /// 소수 넷째 자리까지 비교(반올림 오차로 실패하지 않게).
  bool passes(EvalReport r) => (r.rate * 10000).round() >= (rate * 10000).round();
}
