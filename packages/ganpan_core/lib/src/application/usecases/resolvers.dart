import 'dart:async';

import '../../domain/matching/sign_matcher.dart';
import '../ports/dictionary_repository.dart';
import '../ports/meaning_resolver.dart';

/// 활성 팩 사전으로 풀이한다. 매처는 처음 쓸 때 만들고, 팩이 바뀌면 버린다.
final class LocalDictionaryResolver implements MeaningResolver {
  LocalDictionaryResolver(this._dictionary) {
    _sub = _dictionary.packVersionChanges().listen((_) => _matcher = null);
  }

  final DictionaryRepository _dictionary;
  Future<SignMatcher>? _matcher;
  late final StreamSubscription<int> _sub;

  @override
  Future<Resolution?> resolve(String rawText) async {
    final matcher = await (_matcher ??= _dictionary.all().then(SignMatcher.build));
    final m = matcher.match(rawText);
    return m == null ? null : Resolution(entry: m.entry, match: m, source: ResolutionSource.dictionary);
  }

  Future<void> dispose() => _sub.cancel();
}

/// 앞에서부터 처음 나온 풀이를 쓴다(사전 → v1.2 LLM).
final class ResolverChain implements MeaningResolver {
  const ResolverChain(this._resolvers);

  final List<MeaningResolver> _resolvers;

  @override
  Future<Resolution?> resolve(String rawText) async {
    for (final r in _resolvers) {
      final hit = await r.resolve(rawText);
      if (hit != null) return hit;
    }
    return null;
  }
}
