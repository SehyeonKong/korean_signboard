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
}
