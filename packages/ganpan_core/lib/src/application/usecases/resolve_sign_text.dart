import '../../domain/common/lru.dart';
import '../../domain/matching/normalizer.dart';
import '../ports/meaning_resolver.dart';

/// 카메라 줄 글자 → 사전 풀이(설계서 5, FR-CAM-05). 정규화한 글자로 세션 LRU(200)를 먼저 본다.
/// 못 찾은 결과도 캐시하고, 같은 글자를 동시에 물으면 한 번만 부른다.
final class ResolveSignText {
  ResolveSignText(this._resolver, {int capacity = 200}) : _cache = Lru(capacity);

  final MeaningResolver _resolver;
  final Lru<String, Future<Resolution?>> _cache;

  Future<Resolution?> call(String raw) {
    final key = Normalizer.brandKey(raw);
    final hit = _cache[key];
    if (hit != null) return hit;
    final f = _resolver.resolve(raw);
    _cache[key] = f;
    f.catchError((Object _) {
      _cache.remove(key);
      return null;
    });
    return f;
  }

  /// 팩이 바뀌면 비운다.
  void clear() => _cache.clear();
}
