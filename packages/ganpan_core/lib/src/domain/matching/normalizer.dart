/// 매칭 전 문자열 정리(설계서 3.2).
abstract final class Normalizer {
  static const _sBase = 0xAC00, _sLast = 0xD7A3;
  static const _lBase = 0x1100, _vBase = 0x1161, _tBase = 0x11A7;
  static const _lCount = 19, _vCount = 21, _tCount = 28;
  static const _nCount = _vCount * _tCount; // 588

  static final _notLetterOrDigit = RegExp(r'[^\p{L}\p{N}]', unicode: true);

  /// 매칭용 한글 문자열: 조합형 자모를 완성형으로 결합하고, 완성형 한글 음절만 남긴다
  /// (공백·기호·라틴·숫자·한자·홀로 쓴 자모 제거).
  static String hangul(String raw) {
    final out = StringBuffer();
    for (final c in composeHangul(raw).runes) {
      if (c >= _sBase && c <= _sLast) out.writeCharCode(c);
    }
    return out.toString();
  }

  /// 브랜드 대조용 키: 결합 → 소문자 → 글자·숫자만(공백·기호 제거). 라틴·숫자·한글 유지.
  static String brandKey(String raw) =>
      composeHangul(raw).toLowerCase().replaceAll(_notLetterOrDigit, '');

  /// 한글 조합형 자모(L V [T], LV + T)를 완성형 음절로 결합한다(유니코드 한글 결합 규칙).
  /// 한글 외의 문자는 그대로 둔다. Dart에는 NFC가 없어서 한글만 직접 처리한다.
  static String composeHangul(String s) {
    final out = <int>[];
    for (final c in s.runes) {
      if (out.isNotEmpty) {
        final last = out.last;
        // L + V → LV
        final li = last - _lBase, vi = c - _vBase;
        if (li >= 0 && li < _lCount && vi >= 0 && vi < _vCount) {
          out[out.length - 1] = _sBase + (li * _vCount + vi) * _tCount;
          continue;
        }
        // LV + T → LVT
        final si = last - _sBase, ti = c - _tBase;
        if (si >= 0 && si < _lCount * _nCount && si % _tCount == 0 && ti > 0 && ti < _tCount) {
          out[out.length - 1] = last + ti;
          continue;
        }
      }
      out.add(c);
    }
    return String.fromCharCodes(out);
  }
}
