import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

import '../../builders/builders.dart';

final _now = DateTime.utc(2026, 10, 21, 9);

final _catalog = CategoryCatalog([
  for (final (id, order, essential) in [('transit', 100, true), ('food', 300, false), ('medical', 400, true)])
    Category(
      id: id,
      order: order,
      name: {'en': id},
      kind: CategoryKind.place,
      essential: essential,
      light: const Rgb(0, 0, 0),
      dark: const Rgb(255, 255, 255),
    ),
]);

const _stops = ['incheon', 'myeongdong', 'gyeongbokgung', 'busan'];

/// 상황 하나: 항목, 상태, 카드 행을 모아 plan을 부른다.
final class _World {
  final entries = <SignEntry>[];
  final states = <String, ReviewState>{};
  final cards = <String, StudyCard>{};

  void add(String id, {String cat = 'food', String? stop, bool basic = false}) =>
      entries.add(SignEntryBuilder().id(id).category(cat).stop(stop).basic(basic).build());

  /// 이미 본 카드. dueInDays가 0 이하면 만기.
  void seen(String id, int dueInDays) => states[id] = ReviewState(
        entryId: id,
        phase: SrsPhase.review,
        due: _now.add(Duration(days: dueInDays)),
        reps: 2,
        lastReview: _now.subtract(const Duration(days: 3)),
      );

  List<String> plan({
    bool freeTravel = false,
    StudyScope scope = const ScopeAll(),
    String current = 'myeongdong',
    Set<String> reached = const {'incheon', 'myeongdong'},
    List<String> priority = const [],
    VisitExperience visit = VisitExperience.once,
  }) =>
      RoundPlanner.plan(
        entries: entries,
        catalog: _catalog,
        cards: cards,
        states: states,
        scope: scope,
        stopOrder: _stops,
        currentStopId: current,
        reachedStopIds: reached,
        now: _now,
        priority: priority,
        visit: visit,
        freeTravel: freeTravel,
      );
}

void main() {
  test('ROUND_SIZE = 10', () => expect(RoundPlanner.roundSize, 10));

  test('AC-44: 현재 정거장 3 → 복습 4 → 지나온 정거장 2 → 일반 1', () {
    final w = _World();
    for (var i = 0; i < 5; i++) {
      w.add('g$i');
    }
    for (var i = 0; i < 2; i++) {
      w.add('p$i', stop: 'incheon');
    }
    for (var i = 0; i < 4; i++) {
      w.add('d$i');
      w.seen('d$i', -i); // d3이 가장 오래 만기
    }
    for (var i = 0; i < 3; i++) {
      w.add('l$i', stop: 'myeongdong');
    }
    expect(w.plan(), ['l0', 'l1', 'l2', 'd3', 'd2', 'd1', 'd0', 'p0', 'p1', 'g0']);
  });

  test('① priority(퀴즈 오답 추가)가 맨 앞, 범위 밖 priority는 무시', () {
    final w = _World()
      ..add('l0', stop: 'myeongdong')
      ..add('q1')
      ..add('q2', cat: 'transit');
    expect(w.plan(priority: ['q1']).first, 'q1');
    expect(w.plan(priority: ['q2'], scope: const ScopeCategory('food')), isNot(contains('q2')));
  });

  test('AC-45: 남은 카드가 6장이면 이미 본 카드 중 만기가 가까운 4장을 더해 10장', () {
    final w = _World();
    for (var i = 0; i < 6; i++) {
      w.add('n$i');
    }
    for (var i = 0; i < 6; i++) {
      w.add('s$i');
      w.seen('s$i', 10 - i); // s5가 가장 가까움
    }
    expect(w.plan(), ['n0', 'n1', 'n2', 'n3', 'n4', 'n5', 's5', 's4', 's3', 's2']);
  });

  test('새 카드·만기 복습이 하나도 없으면 빈 회차(All caught up), 조기 복습으로 채우지 않는다', () {
    final w = _World()..add('s0');
    w.seen('s0', 5);
    expect(w.plan(), isEmpty);
  });

  test('아직 안 간 정거장 카드는 범위가 All이면 안 나온다', () {
    final w = _World()..add('b0', stop: 'busan');
    expect(w.plan(), isEmpty);
  });

  group('학습 범위', () {
    _World world() => _World()
      ..add('f0')
      ..add('t0', cat: 'transit')
      ..add('m0', cat: 'medical')
      ..add('t1', cat: 'transit', stop: 'myeongdong');

    test('Essentials = essential 카테고리 합집합', () {
      expect(world().plan(scope: const ScopeEssentials()), ['t1', 't0', 'm0']);
    });

    test('Category(food)', () => expect(world().plan(scope: const ScopeCategory('food')), ['f0']));

    test('Favorites = ★ 카드만', () {
      final w = world()..cards['m0'] = StudyCard(entryId: 'm0', favorite: true, updatedAt: _now);
      expect(w.plan(scope: const ScopeFavorites()), ['m0']);
    });

    test('My Street = 카메라에서 추가한 카드만', () {
      final w = world()..cards['f0'] = StudyCard(entryId: 'f0', streetAddedAt: _now, updatedAt: _now);
      expect(w.plan(scope: const ScopeMyStreet()), ['f0']);
    });

    test('팩에서 사라진 카테고리 범위는 All처럼', () {
      expect(world().plan(scope: const ScopeCategory('gone')), hasLength(4));
    });

    test('AC-60: Food 범위 → 모두 Food, 안 간 정거장 Food 카드로도 채운다(정거장 order 순)', () {
      final w = _World()
        ..add('f0')
        ..add('fb', stop: 'busan')
        ..add('fg', stop: 'gyeongbokgung')
        ..add('t0', cat: 'transit');
      expect(w.plan(scope: const ScopeCategory('food')), ['f0', 'fg', 'fb']);
    });

    test('덱에서 뺀 카드와 보관(archived) 카드는 후보가 아니다', () {
      final w = world()
        ..cards['f0'] = StudyCard(entryId: 'f0', inDeck: false, updatedAt: _now)
        ..cards['t0'] = StudyCard(entryId: 't0', archived: true, updatedAt: _now);
      expect(w.plan(), ['t1', 'm0']);
    });
  });

  group('방문 경험(AC-51)', () {
    _World world() {
      final w = _World();
      for (var i = 0; i < 3; i++) {
        w.add('b$i', basic: true);
      }
      for (var i = 0; i < 5; i++) {
        w.add('g$i');
      }
      w
        ..add('p0', stop: 'incheon')
        ..add('p1', stop: 'incheon')
        ..add('l0', stop: 'myeongdong');
      return w;
    }

    test("'처음' → 현재 정거장·복습 다음에 기본 표지 3장, 그다음 지나온 정거장·일반", () {
      expect(world().plan(visit: VisitExperience.first),
          ['l0', 'b0', 'b1', 'b2', 'p0', 'p1', 'g0', 'g1', 'g2', 'g3']);
    });

    test("'한 번' → 일반 카드 중 기본 표지가 아닌 카드가 먼저", () {
      expect(world().plan(visit: VisitExperience.once),
          ['l0', 'p0', 'p1', 'g0', 'g1', 'g2', 'g3', 'g4', 'b0', 'b1']);
    });

    test("'두 번 이상'의 순서는 '한 번'과 같다", () {
      expect(world().plan(visit: VisitExperience.repeat), world().plan(visit: VisitExperience.once));
    });
  });

  test('자유 여행(FR-ROUTE-08a): 고른 정거장 카드 3장 모두 — 새 카드 먼저, 본 카드는 만기가 가까운 순', () {
    final w = _World()
      ..add('l_new', stop: 'myeongdong')
      ..add('l_far', stop: 'myeongdong')
      ..add('l_near', stop: 'myeongdong')
      ..add('d0');
    w.seen('l_far', 20);
    w.seen('l_near', 2);
    w.seen('d0', -1);
    final q = w.plan(freeTravel: true, reached: const {'incheon', 'myeongdong', 'gyeongbokgung', 'busan'});
    expect(q.take(4), ['l_new', 'l_near', 'l_far', 'd0']);
    expect(q.where((id) => id == 'l_near'), hasLength(1));
  });
}
