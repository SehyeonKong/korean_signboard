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
  SignMatcher._(this._brandKeys, this._exact, this._partial, this._fuzzy);

  factory SignMatcher.build(List<SignEntry> entries) {
    final brandKeys = <(String key, bool wholeToken, SignEntry e)>[];
    final exact = <String, List<SignEntry>>{};
    final partial = <String, List<_Pattern>>{};
    final fuzzy = <(String jamo, int syllables, SignEntry e)>[];

    for (final e in entries) {
      final words = {e.keyword, ...e.aliases};
      for (final w in words) {
        if (e.matchType == MatchType.brand) {
          final k = Normalizer.brandKey(w);
          if (k.isNotEmpty) brandKeys.add((k, _asciiOnly.hasMatch(k) && k.length <= 2, e));
        }
        final h = Normalizer.hangul(w);
        if (h.isEmpty) continue;
        // 라틴·숫자가 섞인 단어(PC방, 지에스25)의 한글 조각은 색인하지 않는다: '방'처럼 짧은 조각이 아무 데나 걸린다.
        // 그런 단어는 brand 유형의 브랜드 대조로만 찾는다.
        if (h.length != Normalizer.brandKey(w).length) continue;
        (exact[h] ??= []).add(e);
        if (e.matchType == MatchType.exact) continue; // exact 유형은 정확 일치로만
        (partial[h] ??= []).add(_Pattern(e, h.length));
        if (h.length >= 3) fuzzy.add((Jamo.decompose(h), h.length, e));
      }
    }
    // 퍼지는 우선순위(brand > category), 긴 것, id 순으로 본다.
    fuzzy.sort((a, b) {
      final p = _rank(a.$3).compareTo(_rank(b.$3));
      if (p != 0) return p;
      if (a.$2 != b.$2) return b.$2.compareTo(a.$2);
      return a.$3.id.compareTo(b.$3.id);
    });
    return SignMatcher._(brandKeys, exact, AhoCorasick(partial), fuzzy);
  }

  static final _asciiOnly = RegExp(r'^[a-z0-9]+$');
  static final _tokenSplit = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  final List<(String, bool, SignEntry)> _brandKeys;
  final Map<String, List<SignEntry>> _exact;
  final AhoCorasick<_Pattern> _partial;
  final List<(String, int, SignEntry)> _fuzzy;

  /// brand > category > exact.
  static int _rank(SignEntry e) => switch (e.matchType) {
        MatchType.brand => 0,
        MatchType.category => 1,
        MatchType.exact => 2,
      };

  MatchResult? match(String raw) =>
      _brand(raw) ?? _byHangul(raw, Normalizer.hangulMapped(raw));

  /// 1. 브랜드 선행 대조: 대소문자·공백·기호 무시 부분 포함. 2글자 이하 라틴 키는 낱말 전체가 같을 때만.
  MatchResult? _brand(String raw) {
    if (_brandKeys.isEmpty) return null;
    final m = Normalizer.brandMapped(raw);
    final tokens = raw.toLowerCase().split(_tokenSplit).toSet();
    (int start, int end, SignEntry e)? best;
    for (final (key, wholeToken, e) in _brandKeys) {
      if (wholeToken && !tokens.contains(key)) continue;
      final at = m.text.lastIndexOf(key);
      if (at < 0) continue;
      final cand = (at, at + key.length, e);
      if (best == null || _better(cand, best)) best = cand;
    }
    if (best == null) return null;
    return _result(raw, m, best.$1, best.$2, best.$3, MatchKind.brand);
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
    // 5. 자모 퍼지: 3음절 이상 키워드, 길이 k 창을 뒤에서부터, 편집거리 ≤ 1인 첫 후보.
    //    부분 포함이 있으면 그보다 긴 키워드만 본다(오타 난 긴 키워드가 짧은 업종 단어에 지지 않게: "산겹살식당").
    final fuzzy = _fuzzyHit(h, longerThan: best == null ? 0 : best.end - best.start);
    if (fuzzy != null) return _result(raw, m, fuzzy.$1, fuzzy.$2, fuzzy.$3, MatchKind.fuzzy);
    if (best != null) return _result(raw, m, best.start, best.end, best.value.entry, MatchKind.partial);
    return null;
  }

  (int, int, SignEntry)? _fuzzyHit(String h, {required int longerThan}) {
    for (final (jamo, k, e) in _fuzzy) {
      if (k <= longerThan) continue;
      for (var i = h.length - k; i >= 0; i--) {
        if (Jamo.withinOne(Jamo.decompose(h.substring(i, i + k)), jamo)) return (i, i + k, e);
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
