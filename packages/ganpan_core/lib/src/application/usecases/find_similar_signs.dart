import 'dart:async';

import '../../domain/matching/sign_matcher.dart';
import '../../domain/similar/similar_signs.dart';
import '../ports/dictionary_repository.dart';
import 'translation_usecases.dart';

/// 시트의 비슷한 간판(설계서 5·3.9). 색인은 처음 쓸 때 만들고 팩이 바뀌면 버린다.
/// ④는 영어 번역으로 대조하므로, 앱 언어가 영어가 아니면 ko → en을 한 번 더 번역한다(캐시됨, 모델 없으면 생략).
final class FindSimilarSigns {
  FindSimilarSigns(this._dictionary, this._translate) {
    _sub = _dictionary.packVersionChanges().listen((_) => _index = null);
  }

  final DictionaryRepository _dictionary;
  final TranslateLine _translate;
  Future<SimilarSigns>? _index;
  late final StreamSubscription<int> _sub;

  Future<List<SimilarItem>> call({
    MatchResult? match,
    required String raw,
    String? translation,
    required String lang,
    List<String> userImages = const [],
  }) async {
    final index = await (_index ??= _dictionary.all().then(SimilarSigns.build));
    final mtEn = lang == 'en' ? translation : await _translate(raw, 'en');
    return index.find(match: match, raw: raw, mtEn: mtEn, userImages: userImages);
  }

  Future<void> dispose() => _sub.cancel();
}
