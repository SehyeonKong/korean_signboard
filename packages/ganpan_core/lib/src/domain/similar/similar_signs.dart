import 'dart:math' as math;

import '../dictionary/sign_entry.dart';
import '../matching/normalizer.dart';
import '../matching/sign_matcher.dart';

/// 왜 비슷한 간판에 들어갔는지(설계서 3.9 단계).
enum SimilarReason { samePhoto, related, bigram, translation, category }

final class SimilarItem {
  const SimilarItem(this.entry, this.score, this.reason, {this.imageId});

  final SignEntry entry;

  /// 대표 사진(①은 그 사진, 나머지는 팩 첫 사진). 없으면 null.
  final String? imageId;
  final int score;
  final SimilarReason reason;

  @override
  String toString() => 'SimilarItem(${entry.id}, $imageId, $score, ${reason.name})';
}

/// 비슷한 간판(PRD FR-SIMILAR, 설계서 3.9). 순수: 색인은 한 번 만들고 [find]는 네트워크 없이 계산한다.
final class SimilarSigns {
  SimilarSigns._(this._entries, this._bigrams, this._labelWords, this._meaningWords);

  factory SimilarSigns.build(List<SignEntry> entries) {
    final sorted = [...entries]..sort((a, b) => a.id.compareTo(b.id));
    return SimilarSigns._(
      sorted,
      {for (final e in sorted) e.id: [for (final k in [e.keyword, ...e.aliases]) _bigramsOf(k)]},
      {for (final e in sorted) e.id: _words(e.translations['en']?.label ?? '', minLength: 3)},
      {for (final e in sorted) e.id: _words(e.translations['en']?.meaning ?? '', minLength: 4)},
    );
  }

  static const limit = 6;
  static const minJaccard = 0.25;

  final List<SignEntry> _entries;
  final Map<String, List<Set<String>>> _bigrams;
  final Map<String, Set<String>> _labelWords;
  final Map<String, Set<String>> _meaningWords;

  /// [match]는 사전 매칭(없으면 null), [raw]는 카메라가 읽은 원문, [mtEn]은 영어 기계 번역(없으면 ④ 생략),
  /// [userImages]는 매칭 항목에 사용자가 찍어 둔 사진(① 맨 앞).
  List<SimilarItem> find({MatchResult? match, required String raw, String? mtEn, List<String> userImages = const []}) {
    final self = match?.entry;
    final items = <SimilarItem>[];
    final best = <String, SimilarItem>{};
    void offer(SignEntry e, int score, SimilarReason r) {
      if (e.id == self?.id) return;
      final cur = best[e.id];
      if (cur == null || score > cur.score) {
        best[e.id] = SimilarItem(e, score, r, imageId: e.imageIds.isEmpty ? null : e.imageIds.first);
      }
    }

    if (self != null) {
      // ① 매칭 항목의 다른 사진(사용자 사진 먼저). 1장뿐이면 지금 본 카드와 같아 보여 뺀다
      final photos = [...userImages, ...self.imageIds];
      if (photos.length >= 2) {
        for (final (i, img) in photos.indexed) {
          items.add(SimilarItem(self, 1000 - i, SimilarReason.samePhoto, imageId: img));
        }
      }
      // ② related
      final byId = {for (final e in _entries) e.id: e};
      for (final (i, id) in self.related.indexed) {
        final e = byId[id];
        if (e != null) offer(e, 800 - i, SimilarReason.related);
      }
    }
    // ③ bigram Jaccard
    final rawBigrams = _bigramsOf(raw);
    if (rawBigrams.isNotEmpty) {
      for (final e in _entries) {
        final j = _bigrams[e.id]!.map((b) => _jaccard(rawBigrams, b)).fold(0.0, math.max);
        if (j >= minJaccard) offer(e, 600 + (100 * j).round(), SimilarReason.bigram);
      }
    }
    // ④ 영어 번역 단어
    final mtWords = mtEn == null ? const <String>{} : _words(mtEn, minLength: 3);
    if (mtWords.isNotEmpty) {
      for (final e in _entries) {
        var points = 0;
        for (final w in mtWords) {
          if (_labelWords[e.id]!.contains(w)) {
            points += 2;
          } else if (_meaningWords[e.id]!.contains(w)) {
            points += 1;
          }
        }
        if (points > 0) offer(e, 400 + 25 * points, SimilarReason.translation);
      }
    }
    // ⑤ 같은 카테고리
    if (self != null) {
      for (final e in _entries) {
        if (e.categoryId == self.categoryId) offer(e, 200, SimilarReason.category);
      }
    }

    final rest = best.values.toList()
      ..sort((a, b) => a.score != b.score ? b.score.compareTo(a.score) : a.entry.id.compareTo(b.entry.id));
    return [...items, ...rest].take(limit).toList();
  }

  static Set<String> _bigramsOf(String s) {
    final h = Normalizer.hangul(s);
    return {for (var i = 0; i + 2 <= h.length; i++) h.substring(i, i + 2)};
  }

  static double _jaccard(Set<String> a, Set<String> b) {
    if (a.isEmpty || b.isEmpty) return 0;
    final inter = a.intersection(b).length;
    return inter / (a.length + b.length - inter);
  }

  static const _stop = {
    'the', 'and', 'for', 'with', 'from', 'this', 'that', 'here', 'there', 'your', 'you', 'are', 'was', 'not', 'but',
    'have', 'has', 'like', 'its', 'into', 'out', 'all', 'any', 'one', 'can', 'get', 'they', 'them', 'then', 'than',
    'also', 'same', 'some', 'more', 'most', 'very', 'just', 'only', 'other', 'such', 'what', 'when', 'where', 'which',
    'who', 'why', 'how', 'look', 'place', 'shop', 'store', 'sign', 'word', 'korean', 'newer',
    // 지명
    'seoul', 'busan', 'korea', 'incheon', 'jeju', 'daegu', 'gwangju', 'daejeon', 'ulsan', 'gyeongju', 'jeonju',
  };

  /// 소문자 라틴 단어(길이 [minLength] 이상, 불용어·지명 제외, 끝 s는 떼어 단수형으로).
  static Set<String> _words(String s, {required int minLength}) {
    final out = <String>{};
    for (final m in RegExp('[a-z]+').allMatches(s.toLowerCase())) {
      var w = m[0]!;
      if (w.length > 3 && w.endsWith('s') && !w.endsWith('ss') && !w.endsWith('ies')) w = w.substring(0, w.length - 1);
      if (w.length >= minLength && !_stop.contains(w)) out.add(w);
    }
    return out;
  }
}
