import '../dictionary/sign_entry.dart';
import 'aho_corasick.dart';
import 'jamo.dart';
import 'normalizer.dart';

enum MatchKind { brand, exact, partial, fuzzy }

final class MatchResult {
  const MatchResult({required this.entry, required this.kind, required this.matchedText, required this.span});

  final SignEntry entry;
  final MatchKind kind;

  /// 원문에서 걸린 부분. 예: "행복 분식!"의 "분식"
  final String matchedText;

  /// 원문의 [start, end) (UTF-16 코드 단위). 상세 시트에서 강조할 때 쓴다.
  final (int, int) span;

  @override
  String toString() => 'MatchResult(${entry.id}, ${kind.name}, "$matchedText")';
}

/// 간판 문자열 → 사전 항목(설계서 3.2). 순수하고 상태가 없다. 팩을 바꿀 때 다시 build한다.
final class SignMatcher {
  SignMatcher._(this._brandKeys, this._wordKeys, this._exact, this._partial, this._fuzzy);

  factory SignMatcher.build(List<SignEntry> entries) {
    final brandKeys = <(String key, bool wholeToken, SignEntry e)>[];
    final wordKeys = <(String key, bool wholeToken, SignEntry e)>[];
    final exact = <String, List<SignEntry>>{};
    final partial = <String, List<_Pattern>>{};
    final fuzzy = <(String text, List<int> jamo, SignEntry e)>[];

    for (final e in entries) {
      final words = {e.keyword, ...e.aliases};
      for (final w in words) {
        if (e.matchType == MatchType.brand) {
          final k = Normalizer.brandKey(w);
          if (k.isNotEmpty) brandKeys.add((k, _asciiOnly.hasMatch(k) && k.length <= 2, e));
        }
        final h = Normalizer.hangul(w);
        final k = Normalizer.brandKey(w);
        // 라틴·숫자가 섞인 단어(PC방, 119안전센터, COFFEE)의 한글 조각은 색인하지 않는다: '방'처럼 짧은 조각이 아무 데나 걸린다.
        // 그런 단어는 통째로만 찾는다(brand 유형은 브랜드 대조, 나머지는 낱말 대조).
        if (h.length != k.length) {
          if (e.matchType != MatchType.brand && k.isNotEmpty) {
            wordKeys.add((k, _asciiOnly.hasMatch(k) && k.length <= 2, e));
          }
          continue;
        }
        (exact[h] ??= []).add(e);
        if (e.matchType == MatchType.exact) continue; // exact 유형은 정확 일치로만
        (partial[h] ??= []).add(_Pattern(e, h.length));
        if (h.length >= 2) fuzzy.add((h, Jamo.decompose(h).runes.toList(), e));
      }
    }
    // 퍼지는 우선순위(brand > category), 긴 것, id 순으로 본다.
    fuzzy.sort((a, b) {
      final p = _rank(a.$3).compareTo(_rank(b.$3));
      if (p != 0) return p;
      if (a.$1.length != b.$1.length) return b.$1.length.compareTo(a.$1.length);
      return a.$3.id.compareTo(b.$3.id);
    });
    return SignMatcher._(brandKeys, wordKeys, exact, AhoCorasick(partial), fuzzy);
  }

  static final _asciiOnly = RegExp(r'^[a-z0-9]+$');
  static final _tokenSplit = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  final List<(String, bool, SignEntry)> _brandKeys;
  final List<(String, bool, SignEntry)> _wordKeys;
  final Map<String, List<SignEntry>> _exact;
  final AhoCorasick<_Pattern> _partial;
  final List<(String, List<int>, SignEntry)> _fuzzy;

  /// brand > category > exact.
  static int _rank(SignEntry e) => switch (e.matchType) {
        MatchType.brand => 0,
        MatchType.category => 1,
        MatchType.exact => 2,
      };

  MatchResult? match(String raw) =>
      _keyed(raw, _brandKeys) ?? _keyed(raw, _wordKeys) ?? _byHangul(raw, Normalizer.hangulMapped(raw));

  /// 1. 브랜드 선행 대조: 대소문자·공백·기호 무시 부분 포함. 2글자 이하 라틴 키는 낱말 전체가 같을 때만.
  /// 2. 같은 방식으로 brand가 아닌 항목의 라틴·숫자 단어(119안전센터, COFFEE). 브랜드가 하나라도 걸리면 브랜드가 먼저다.
  MatchResult? _keyed(String raw, List<(String, bool, SignEntry)> keys) {
    if (keys.isEmpty) return null;
    final m = Normalizer.brandMapped(raw);
    final tokens = raw.toLowerCase().split(_tokenSplit).toSet();
    (int start, int end, SignEntry e)? best;
    for (final (key, wholeToken, e) in keys) {
      if (wholeToken && !tokens.contains(key)) continue;
      final at = m.text.lastIndexOf(key);
      if (at < 0) continue;
      final cand = (at, at + key.length, e);
      if (best == null || _better(cand, best)) best = cand;
    }
    if (best == null) return null;
    final kind = best.$3.matchType == MatchType.brand
        ? MatchKind.brand
        : best.$2 - best.$1 == m.text.length
            ? MatchKind.exact
            : MatchKind.partial;
    return _result(raw, m, best.$1, best.$2, best.$3, kind);
  }

  /// 길이가 길수록, 같으면 뒤쪽일수록 낫다.
  static bool _better((int, int, SignEntry) a, (int, int, SignEntry) b) {
    final la = a.$2 - a.$1, lb = b.$2 - b.$1;
    return la != lb ? la > lb : a.$1 > b.$1;
  }

  MatchResult? _byHangul(String raw, MappedText m) {
    final h = m.text;
    if (h.isEmpty) return null;

    // 3. 정확 일치
    final ex = _exact[h];
    if (ex != null) {
      final e = (List.of(ex)..sort((a, b) => _rank(a).compareTo(_rank(b)))).first;
      return _result(raw, m, 0, h.length, e, MatchKind.exact);
    }

    // 4. 부분 포함: ① matchType ② 길이 ③ 뒤쪽
    AcHit<_Pattern>? best;
    for (final hit in _partial.findAll(h)) {
      if (best == null) {
        best = hit;
        continue;
      }
      final r = _rank(hit.value.entry).compareTo(_rank(best.value.entry));
      if (r < 0 || (r == 0 && _better((hit.start, hit.end, hit.value.entry), (best.start, best.end, best.value.entry)))) {
        best = hit;
      }
    }
    // 5. 자모 퍼지: 길이 k 창을 뒤에서부터, OCR 오타 비용(Jamo.ocrCost)이 한도 안인 첫 후보.
    //    3음절 이상은 3(자모 1개 + 비슷한 짝 1개), 2음절은 1(비슷한 짝 1개: 약굮 → 약국)까지(D42).
    //    부분 포함이 있으면 그보다 긴 키워드만, 그 글자와 겹치지 않는 창만 본다(오타 난 긴 키워드가 짧은 업종 단어에
    //    지지 않게: "산겹살식당". 바르게 읽힌 글자를 오타로 다시 읽지 않게: "어린이공원"의 "이공원" ≠ 이용원).
    final fuzzy = _fuzzyHit(h, partial: best == null ? null : (best.start, best.end));
    if (fuzzy != null) return _result(raw, m, fuzzy.$1, fuzzy.$2, fuzzy.$3, MatchKind.fuzzy);
    if (best != null) return _result(raw, m, best.start, best.end, best.value.entry, MatchKind.partial);
    return null;
  }

  (int, int, SignEntry)? _fuzzyHit(String h, {required (int, int)? partial}) {
    final longerThan = partial == null ? 0 : partial.$2 - partial.$1;
    // 음절마다 한 번만 나눈다. 창의 자모 열은 음절 거름망을 통과한 창만 만든다.
    final syllables = [for (var i = 0; i < h.length; i++) Jamo.decompose(h[i]).runes.toList()];
    for (final (text, jamo, e) in _fuzzy) {
      final k = text.length;
      if (k <= longerThan || k > h.length) continue;
      final max = k >= 3 ? 3 : 1;
      // 자모 오타 1~2개는 음절을 1~2개만 바꾼다: 그보다 많이 다른 창은 DP 전에 버린다.
      final maxSyllables = k >= 3 ? 2 : 1;
      for (var i = h.length - k; i >= 0; i--) {
        if (partial != null && i < partial.$2 && partial.$1 < i + k) continue;
        var diff = 0;
        for (var s = 0; s < k && diff <= maxSyllables; s++) {
          if (h.codeUnitAt(i + s) != text.codeUnitAt(s)) diff++;
        }
        if (diff > maxSyllables) continue;
        final window = [for (var s = i; s < i + k; s++) ...syllables[s]];
        if (Jamo.ocrCostRunes(window, jamo, max: max) <= max) return (i, i + k, e);
      }
    }
    return null;
  }

  static MatchResult _result(String raw, MappedText m, int start, int end, SignEntry e, MatchKind kind) {
    final (rs, re) = m.rawSpan(start, end);
    return MatchResult(entry: e, kind: kind, matchedText: raw.substring(rs, re), span: (rs, re));
  }
}

final class _Pattern {
  const _Pattern(this.entry, this.length);

  final SignEntry entry;
  final int length;
}
