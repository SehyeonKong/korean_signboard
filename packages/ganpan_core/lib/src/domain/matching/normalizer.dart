/// 정규화한 문자열과, 그 글자(UTF-16 코드 단위)마다의 원문 범위.
final class MappedText {
  MappedText._(this.text, this._starts, this._ends);

  final String text;
  final List<int> _starts;
  final List<int> _ends;

  /// 정규화 문자열의 [start, end) → 원문의 [start, end) (UTF-16 코드 단위).
  (int, int) rawSpan(int start, int end) => (_starts[start], _ends[end - 1]);
}

/// 매칭 전 문자열 정리(설계서 3.2).
abstract final class Normalizer {
  static const _sBase = 0xAC00, _sLast = 0xD7A3;
  static const _lBase = 0x1100, _vBase = 0x1161, _tBase = 0x11A7;
  static const _lCount = 19, _vCount = 21, _tCount = 28;
  static const _nCount = _vCount * _tCount; // 588

  static final _letterOrDigit = RegExp(r'^[\p{L}\p{N}]$', unicode: true);

  /// 매칭용 한글 문자열: 조합형 자모를 완성형으로 결합하고, 완성형 한글 음절만 남긴다
  /// (공백·기호·라틴·숫자·한자·홀로 쓴 자모 제거).
  static String hangul(String raw) => hangulMapped(raw).text;

  static MappedText hangulMapped(String raw) =>
      _map(raw, (c) => c >= _sBase && c <= _sLast ? String.fromCharCode(c) : null);

  /// 브랜드 대조용 키: 결합 → 소문자 → 글자·숫자만(공백·기호 제거). 라틴·숫자·한글 유지.
  static String brandKey(String raw) => brandMapped(raw).text;

  static MappedText brandMapped(String raw) => _map(raw, (c) {
        final ch = String.fromCharCode(c);
        return _letterOrDigit.hasMatch(ch) ? ch.toLowerCase() : null;
      });

  /// 한글 조합형 자모(L V [T], LV + T)를 완성형 음절로 결합한다(유니코드 한글 결합 규칙).
  /// 한글 외의 문자는 그대로 둔다. Dart에는 NFC가 없어서 한글만 직접 처리한다.
  static String composeHangul(String s) => String.fromCharCodes(_compose(s).map((r) => r.$1));

  /// 결합한 글자와 그 원문 범위 목록.
  static List<(int rune, int start, int end)> _compose(String s) {
    final out = <(int, int, int)>[];
    var pos = 0;
    for (final c in s.runes) {
      final len = c > 0xFFFF ? 2 : 1;
      if (out.isNotEmpty) {
        final (last, start, _) = out.last;
        // L + V → LV
        final li = last - _lBase, vi = c - _vBase;
        if (li >= 0 && li < _lCount && vi >= 0 && vi < _vCount) {
          out.last = (_sBase + (li * _vCount + vi) * _tCount, start, pos + len);
          pos += len;
          continue;
        }
        // LV + T → LVT
        final si = last - _sBase, ti = c - _tBase;
        if (si >= 0 && si < _lCount * _nCount && si % _tCount == 0 && ti > 0 && ti < _tCount) {
          out.last = (last + ti, start, pos + len);
          pos += len;
          continue;
        }
      }
      out.add((c, pos, pos + len));
      pos += len;
    }
    return out;
  }

  /// 결합한 글자마다 [keep]이 돌려준 문자열을 이어 붙이고 원문 범위를 기록한다(null이면 버림).
  static MappedText _map(String raw, String? Function(int rune) keep) {
    final text = StringBuffer();
    final starts = <int>[], ends = <int>[];
    for (final (c, start, end) in _compose(raw)) {
      final s = keep(c);
      if (s == null) continue;
      text.write(s);
      for (var i = 0; i < s.length; i++) {
        starts.add(start);
        ends.add(end);
      }
    }
    return MappedText._(text.toString(), starts, ends);
  }
}
