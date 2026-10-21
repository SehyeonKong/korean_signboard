import '../dictionary/category.dart';
import '../dictionary/sign_entry.dart';
import 'review.dart';
import 'study_card.dart';

/// 학습 범위(PRD FR-SRS-08).
sealed class StudyScope {
  const StudyScope();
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

/// 한국 방문 경험(PRD FR-ONBOARD). 답이 없으면 once.
enum VisitExperience { first, once, repeat }

/// 회차 카드 고르기(설계서 3.3, PRD FR-SRS-02). 순수 함수.
abstract final class RoundPlanner {
  static const roundSize = 10;

  /// 순서: ① priority ② 현재 정거장 새 카드 ③ 만기 복습(오래된 순) ④ 지나온 정거장 새 카드
  /// ⑤ 정거장 없는 새 카드 ⑥ (범위 ≠ All) 안 간 정거장 새 카드(정거장 order 순).
  /// 앞에서 10장. 1장 이상 9장 이하면 이미 본 카드 중 만기가 가까운 순으로 채운다(조기 복습).
  static List<String> plan({
    required List<SignEntry> entries,
    required CategoryCatalog catalog,
    required Map<String, StudyCard> cards,
    required Map<String, ReviewState> states,
    required StudyScope scope,
    required List<String> stopOrder,
    required String? currentStopId,
    required Set<String> reachedStopIds,
    required DateTime now,
    List<String> priority = const [],
    VisitExperience visit = VisitExperience.once,
  }) {
    // 팩에서 사라진 카테고리 범위는 All처럼 본다.
    final effective = scope is ScopeCategory && catalog.byId(scope.categoryId) == null ? const ScopeAll() : scope;
    StudyCard card(String id) => cards[id] ?? StudyCard.absent(id);

    bool inScope(SignEntry e) {
      final c = card(e.id);
      if (!c.studyable) return false;
      return switch (effective) {
        ScopeAll() => true,
        ScopeEssentials() => catalog.byId(e.categoryId)?.essential ?? false,
        ScopeCategory(:final categoryId) => e.categoryId == categoryId,
        ScopeFavorites() => c.favorite,
        ScopeMyStreet() => c.streetAddedAt != null,
      };
    }

    final pool = entries.where(inScope).toList();
    final poolIds = {for (final e in pool) e.id};
    final pri = <String>{for (final id in priority) if (poolIds.contains(id)) id}.toList();
    final priSet = pri.toSet();
    bool isNew(SignEntry e) => !priSet.contains(e.id) && states[e.id] == null;

    final local = [for (final e in pool) if (isNew(e) && e.stopId == currentStopId && e.stopId != null) e];
    final due = [
      for (final e in pool)
        if (!priSet.contains(e.id) && (states[e.id]?.isDue(now) ?? false)) e,
    ]..sort((a, b) => states[a.id]!.due.compareTo(states[b.id]!.due));
    final missed = [
      for (final e in pool)
        if (isNew(e) && e.stopId != null && e.stopId != currentStopId && reachedStopIds.contains(e.stopId)) e,
    ];
    final general = [for (final e in pool) if (isNew(e) && e.stopId == null) e];
    final stopIndex = {for (final (i, s) in stopOrder.indexed) s: i};
    final ahead = effective is ScopeAll
        ? <SignEntry>[]
        : ([
            for (final e in pool)
              if (isNew(e) && e.stopId != null && !reachedStopIds.contains(e.stopId)) e,
          ]..sort((a, b) => (stopIndex[a.stopId] ?? 1 << 30).compareTo(stopIndex[b.stopId] ?? 1 << 30)));

    bool basic(SignEntry e) => e.basic;
    bool notBasic(SignEntry e) => !e.basic;
    final ordered = <SignEntry>[
      ...local,
      ...due,
      if (visit == VisitExperience.first) ...[
        ...missed.where(basic),
        ...general.where(basic),
        ...missed.where(notBasic),
        ...general.where(notBasic),
      ] else ...[
        ...missed,
        ...general.where(notBasic),
        ...general.where(basic),
      ],
      ...ahead,
    ];

    final queue = [...pri, ...ordered.map((e) => e.id)].take(roundSize).toList();
    if (queue.isNotEmpty && queue.length < roundSize) {
      final inQueue = queue.toSet();
      final early = [
        for (final e in pool)
          if (!inQueue.contains(e.id) && states[e.id] != null) e,
      ]..sort((a, b) => states[a.id]!.due.compareTo(states[b.id]!.due));
      queue.addAll(early.take(roundSize - queue.length).map((e) => e.id));
    }
    return queue;
  }
}
