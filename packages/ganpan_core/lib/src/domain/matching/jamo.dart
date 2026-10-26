/// 한글 음절의 자모 분해와 퍼지 비교(설계서 3.2 5단계).
abstract final class Jamo {
  static const _sBase = 0xAC00, _sLast = 0xD7A3;

  /// 가~힣을 조합형 자모(초성 U+1100~, 중성 U+1161~, 종성 U+11A8~)로 나눈다.
  /// 종성이 없으면 생략한다. 한글 음절이 아닌 글자는 그대로 둔다.
  static String decompose(String s) {
    final out = <int>[];
    for (final c in s.runes) {
      if (c < _sBase || c > _sLast) {
        out.add(c);
        continue;
      }
      final i = c - _sBase;
      out
        ..add(0x1100 + i ~/ 588)
        ..add(0x1161 + (i % 588) ~/ 28);
      final t = i % 28;
      if (t != 0) out.add(0x11A7 + t);
    }
    return String.fromCharCodes(out);
  }

  /// 편집거리(Levenshtein)가 1 이하인가. 밴드 1만 보므로 O(n).
  static bool withinOne(String a, String b) {
    final x = a.runes.toList(), y = b.runes.toList();
    if ((x.length - y.length).abs() > 1) return false;
    var i = 0, j = 0, edits = 0;
    while (i < x.length && j < y.length) {
      if (x[i] == y[j]) {
        i++;
        j++;
        continue;
      }
      if (++edits > 1) return false;
      if (x.length > y.length) {
        i++; // x에서 삭제
      } else if (x.length < y.length) {
        j++; // x에 삽입
      } else {
        i++; // 치환
        j++;
      }
    }
    return edits + (x.length - i) + (y.length - j) <= 1;
  }

  /// OCR 오타 비용(반 단위 정수): 같으면 0, 글꼴이 비슷한 짝([_similar]) 치환은 1, 나머지 치환·삽입·삭제는 2.
  /// max를 넘으면 더 보지 않고 max + 1을 돌려준다(D42).
  static int ocrCost(String a, String b, {required int max}) =>
      ocrCostRunes(a.runes.toList(), b.runes.toList(), max: max);

  /// [ocrCost]를 미리 나눈 코드 포인트 목록으로(매처가 창마다 다시 나누지 않게).
  static int ocrCostRunes(List<int> x, List<int> y, {required int max}) {
    if ((x.length - y.length).abs() * 2 > max) return max + 1;
    var prev = List<int>.generate(y.length + 1, (j) => j * 2);
    var cur = List<int>.filled(y.length + 1, 0);
    for (var i = 1; i <= x.length; i++) {
      cur[0] = i * 2;
      var rowMin = cur[0];
      for (var j = 1; j <= y.length; j++) {
        final sub = prev[j - 1] + _subCost(x[i - 1], y[j - 1]);
        final del = prev[j] + 2, ins = cur[j - 1] + 2;
        cur[j] = sub < del ? (sub < ins ? sub : ins) : (del < ins ? del : ins);
        if (cur[j] < rowMin) rowMin = cur[j];
      }
      if (rowMin > max) return max + 1;
      final t = prev;
      prev = cur;
      cur = t;
    }
    return prev[y.length] > max ? max + 1 : prev[y.length];
  }

  static int _subCost(int p, int q) {
    if (p == q) return 0;
    final a = _letter(p), b = _letter(q);
    if (a == null || b == null || a.$1 != b.$1) return 2;
    return _similar.contains('${a.$2}${b.$2}') || _similar.contains('${b.$2}${a.$2}') ? 1 : 2;
  }

  // 조합형 자모 → (자리, 호환 자모). 자리: 0 초성, 1 중성, 2 종성. 자리가 다르면 짝이 아니다.
  static const _initials = 'ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ';
  static const _vowels = 'ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ';
  static const _finals = 'ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ';

  static (int, String)? _letter(int c) {
    if (c >= 0x1100 && c <= 0x1112) return (0, _initials[c - 0x1100]);
    if (c >= 0x1161 && c <= 0x1175) return (1, _vowels[c - 0x1161]);
    if (c >= 0x11A8 && c <= 0x11C2) return (2, _finals[c - 0x11A8]);
    return null;
  }

  /// 획 하나 차이로 OCR이 자주 헷갈리는 짝. 갈비/갈피처럼 실제 낱말이 갈리는 ㅂ/ㅍ은 넣지 않는다.
  static const _similar = {
    'ㄱㄲ', 'ㄷㄸ', 'ㅂㅃ', 'ㅅㅆ', 'ㅈㅉ', 'ㄱㅋ', 'ㄷㅌ', 'ㅈㅊ', 'ㅇㅎ', //
    'ㅏㅑ', 'ㅓㅕ', 'ㅗㅛ', 'ㅜㅠ', 'ㅐㅒ', 'ㅔㅖ', 'ㅐㅔ',
  };
}
