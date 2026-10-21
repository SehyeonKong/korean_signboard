import '../../domain/dictionary/sign_entry.dart';
import '../../domain/matching/sign_matcher.dart';

/// llm은 v1.2 하이브리드용.
enum ResolutionSource { dictionary, llm }

final class Resolution {
  const Resolution({required this.entry, required this.match, required this.source});

  final SignEntry entry;
  final MatchResult match;
  final ResolutionSource source;
}

/// 간판 문자열 → 풀이(설계서 4장).
abstract interface class MeaningResolver {
  Future<Resolution?> resolve(String rawText);
}
