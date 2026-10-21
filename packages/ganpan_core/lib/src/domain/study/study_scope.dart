/// 학습 범위(PRD FR-SRS-08).
sealed class StudyScope {
  const StudyScope();

  /// 저장용 문자열에서 읽는다. 모르는 값은 All.
  factory StudyScope.decode(String? code) => switch (code) {
        'essentials' => const ScopeEssentials(),
        'favorites' => const ScopeFavorites(),
        'street' => const ScopeMyStreet(),
        final String c when c.startsWith('cat:') && c.length > 4 => ScopeCategory(c.substring(4)),
        _ => const ScopeAll(),
      };

  /// 저장용 문자열: `all` | `essentials` | `favorites` | `street` | `cat:<id>`
  String get code => switch (this) {
        ScopeAll() => 'all',
        ScopeEssentials() => 'essentials',
        ScopeFavorites() => 'favorites',
        ScopeMyStreet() => 'street',
        ScopeCategory(:final categoryId) => 'cat:$categoryId',
      };

  @override
  bool operator ==(Object other) => other is StudyScope && other.code == code;

  @override
  int get hashCode => code.hashCode;
}

final class ScopeAll extends StudyScope {
  const ScopeAll();
}

/// essential인 카테고리의 합집합.
final class ScopeEssentials extends StudyScope {
  const ScopeEssentials();
}

final class ScopeCategory extends StudyScope {
  const ScopeCategory(this.categoryId);

  final String categoryId;
}

final class ScopeFavorites extends StudyScope {
  const ScopeFavorites();
}

final class ScopeMyStreet extends StudyScope {
  const ScopeMyStreet();
}
