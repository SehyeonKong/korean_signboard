import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

import '../builders/builders.dart';
import '../fakes/fakes.dart';

final _t0 = DateTime.utc(2026, 10, 21, 9);

final _catalog = CategoryCatalog([
  const Category(
    id: 'food',
    order: 300,
    name: {'en': 'Food'},
    kind: CategoryKind.place,
    essential: false,
    light: Rgb(0, 0, 0),
    dark: Rgb(0, 0, 0),
  ),
  const Category(
    id: 'transit',
    order: 100,
    name: {'en': 'Transit'},
    kind: CategoryKind.sign,
    essential: true,
    light: Rgb(0, 0, 0),
    dark: Rgb(0, 0, 0),
  ),
]);

final _stops = StopCatalog(regions: const [], stops: [
  for (final (i, id) in ['incheon', 'myeongdong', 'busan'].indexed)
    Stop(id: id, order: (i + 1) * 100, regionId: 'r', name: {'en': id}),
]);

/// 유스케이스 하나를 시험할 세계: 가짜 포트와 유스케이스를 묶는다.
final class _World {
  _World(List<SignEntry> entries) : dict = InMemoryDictionary(entries: entries, categories: _catalog, stops: _stops);

  final repo = InMemoryStudyRepository();
  final InMemoryDictionary dict;
  final settings = InMemorySettingsRepository();
  final clock = MutableClock(_t0);
  final ids = SeqIdGenerator();
  final scheduler = FixedIntervalScheduler();

  StartRound get startRound =>
      StartRound(study: repo, dictionary: dict, settings: settings, clock: clock, ids: ids);
  GradeCard grade(List<int> randoms) =>
      GradeCard(study: repo, scheduler: scheduler, clock: clock, ids: ids, random: ScriptedRandom(randoms));
  UndoLastGrade get undo => UndoLastGrade(study: repo, scheduler: scheduler);
  ToggleFavorite get toggleFavorite => ToggleFavorite(study: repo, clock: clock);
  ApplyVisitExperience get applyVisit =>
      ApplyVisitExperience(study: repo, dictionary: dict, scheduler: scheduler, clock: clock);
  CompleteOnboarding get completeOnboarding => CompleteOnboarding(study: repo, applyVisit: applyVisit, clock: clock);
  SetVisitExperience get setVisit => SetVisitExperience(study: repo, applyVisit: applyVisit);
}

List<SignEntry> _general(int n, {String prefix = 'g', bool basic = false}) =>
    [for (var i = 0; i < n; i++) SignEntryBuilder().id('$prefix$i').basic(basic).build()];

void main() {
  group('StartRound', () {
    test('처음: 첫 정거장에서 여행을 시작하고 10장 회차(번호 1)를 저장한다', () async {
      final w = _World([
        ..._general(12),
        SignEntryBuilder().id('l0').stop('incheon').build(),
      ]);
      final r = (await w.startRound())!;
      expect(r.no, 1);
      expect(r.stopId, 'incheon');
      expect(r.queue, hasLength(10));
      expect(r.queue.first, 'l0');
      expect((await w.repo.openRound())!.id, r.id);
      expect((await w.repo.trip())!.roundNo, 1);
    });

    test('열린 회차가 있으면 그것을 이어한다(FR-SRS-07)', () async {
      final w = _World(_general(12));
      final first = (await w.startRound())!;
      final again = (await w.startRound())!;
      expect(again.id, first.id);
      expect(again.no, 1);
    });

    test('공부할 카드가 없으면 null, 회차 번호는 그대로', () async {
      final w = _World(const []);
      expect(await w.startRound(), isNull);
      expect((await w.repo.trip())!.roundNo, 0);
    });

    test('설정의 학습 범위를 쓴다', () async {
      final w = _World([..._general(3), SignEntryBuilder().id('t0').category('transit').build()]);
      await w.settings.save(const Settings(studyScope: ScopeEssentials()));
      expect((await w.startRound())!.queue, ['t0']);
    });

    test('replaceOpen: 아직 채점 안 한 회차는 번호를 그대로 다시 만든다', () async {
      final w = _World(_general(12));
      final first = (await w.startRound())!;
      final again = (await w.startRound(replaceOpen: true))!;
      expect(again.id, isNot(first.id));
      expect(again.no, 1);
    });

    test('replaceOpen: 채점한 회차를 바꾸면 이전 회차를 닫고 번호를 올린다', () async {
      final w = _World(_general(12));
      final first = (await w.startRound())!;
      await w.grade([])(first, Rating.good);
      final again = (await w.startRound(replaceOpen: true))!;
      expect(again.no, 2);
    });

    test("프로필의 방문 경험을 쓴다('처음' → 기본 표지 먼저)", () async {
      final w = _World([..._general(3), ..._general(2, prefix: 'b', basic: true)]);
      await w.repo.saveProfile(const Profile(visit: VisitExperience.first));
      expect((await w.startRound())!.queue.take(2), ['b0', 'b1']);
    });
  });

  group('GradeCard', () {
    test('첫 good: 기록 1건, 상태 생성, 카드 행 지연 생성, 회차 진행·저장 (AC-06)', () async {
      final w = _World(_general(12));
      final r = (await w.startRound())!;
      final out = await w.grade([])(r, Rating.good);
      final logs = await w.repo.logs('g0');
      expect(logs.single.rating, Rating.good);
      expect(logs.single.id, out.logId);
      expect(logs.single.roundId, r.id);
      expect((await w.repo.state('g0'))!.reps, 1);
      expect(await w.repo.card('g0'), isNotNull);
      expect(out.round.current, 'g1');
      expect((await w.repo.openRound())!.queue, out.round.queue);
    });

    test('again: 난수로 재삽입 위치를 정하고 again 기록', () async {
      final w = _World(_general(12));
      final r = (await w.startRound())!;
      final out = await w.grade([1])(r, Rating.again);
      expect(out.round.queue.indexOf('g0'), 4);
      expect((await w.repo.logs('g0')).single.rating, Rating.again);
    });

    test('스케줄러가 실패하면 아무것도 쓰지 않는다(트랜잭션)', () async {
      final w = _World(_general(12));
      final r = (await w.startRound())!;
      final bad = GradeCard(
          study: w.repo, scheduler: _ThrowingScheduler(), clock: w.clock, ids: w.ids, random: ScriptedRandom([]));
      await expectLater(bad(r, Rating.good), throwsStateError);
      expect(await w.repo.logs('g0'), isEmpty);
      expect((await w.repo.openRound())!.current, 'g0');
    });

    test('끝난 회차는 채점할 수 없다', () async {
      final w = _World(_general(1));
      final r = (await w.startRound())!;
      final done = (await w.grade([])(r, Rating.good)).round;
      expect(done.isFinished, isTrue);
      await expectLater(w.grade([])(done, Rating.good), throwsStateError);
    });
  });

  group('UndoLastGrade (AC-08)', () {
    test('복습 카드: 기록을 무효화하고 상태를 채점 전으로, 회차도 복원', () async {
      final w = _World(_general(12));
      var r = (await w.startRound())!;
      r = (await w.grade([])(r, Rating.good)).round; // g0 첫 채점
      // g0을 다음 회차에서 다시 채점하는 상황을 만든다
      final before = await w.repo.state('g1');
      final out = await w.grade([])(r, Rating.good); // g1
      w.clock.advance(const Duration(minutes: 1));
      final back = await w.undo(out.round, out.logId);
      expect(back.current, 'g1');
      expect(back.queue, r.queue);
      expect((await w.repo.logs('g1')).single.undone, isTrue);
      expect(await w.repo.state('g1'), before); // 새 카드였으니 null로 돌아감
    });

    test('두 번째 채점을 되돌리면 첫 채점 뒤 상태로 replay', () async {
      final w = _World(_general(1));
      var r = (await w.startRound())!;
      r = (await w.grade([0])(r, Rating.again)).round; // g0 again → 다시 맨 앞
      final mid = await w.repo.state('g0');
      w.clock.advance(const Duration(minutes: 10));
      final out = await w.grade([])(r, Rating.good);
      final back = await w.undo(out.round, out.logId);
      expect(await w.repo.state('g0'), mid);
      expect(back.current, 'g0');
    });
  });

  group('ToggleFavorite (AC-09)', () {
    test('행이 없으면 만들고 켠다, 다시 누르면 끈다', () async {
      final w = _World(_general(1));
      expect(await w.toggleFavorite('g0'), isTrue);
      expect((await w.repo.card('g0'))!.favorite, isTrue);
      expect(await w.toggleFavorite('g0'), isFalse);
      expect((await w.repo.card('g0'))!.favorite, isFalse);
    });
  });

  group('방문 경험 (AC-52)', () {
    List<SignEntry> entries() => [
          ..._general(2, prefix: 'b', basic: true), // 일반 기본 표지
          SignEntryBuilder().id('seen_b').basic().build(),
          SignEntryBuilder().id('ipguk').stop('incheon').basic().build(), // 지역 기본 표지
          ..._general(3),
        ];

    test("'두 번 이상': 안 본 일반 기본 표지만 복습 상태(만기 7일), 오늘 회차에 안 나옴", () async {
      final w = _World(entries());
      final seen = ReviewState(entryId: 'seen_b', phase: SrsPhase.learning, due: _t0, reps: 1, lastReview: _t0);
      await w.repo.putState(seen);
      expect(await w.applyVisit(VisitExperience.repeat), 2);
      final b0 = (await w.repo.state('b0'))!;
      expect(b0.phase, SrsPhase.review);
      expect(b0.due, _t0.add(const Duration(days: 7)));
      expect(await w.repo.logs('b0'), isEmpty); // 기록은 남기지 않는다
      expect(await w.repo.state('seen_b'), seen); // 이미 본 카드는 그대로
      expect(await w.repo.state('ipguk'), isNull); // 지역 카드는 새 카드로 남는다
      final r = (await w.startRound())!;
      expect(r.queue, containsAllInOrder(['ipguk']));
      expect(r.queue, isNot(contains('b0')));
    });

    test("'처음'·'한 번'은 상태를 바꾸지 않는다", () async {
      final w = _World(entries());
      expect(await w.applyVisit(VisitExperience.first), 0);
      expect(await w.applyVisit(VisitExperience.once), 0);
      expect(await w.repo.states(), isEmpty);
    });

    test('CompleteOnboarding: 완료 시각과 답을 저장하고 적용한다', () async {
      final w = _World(entries());
      await w.completeOnboarding(VisitExperience.repeat);
      expect(await w.repo.profile(), Profile(visit: VisitExperience.repeat, onboardedAt: _t0));
      expect(await w.repo.state('b0'), isNotNull);
    });

    test('설정에서 바꾸기: 답만 바꾸고 안내 완료 시각은 그대로, repeat이면 적용 (FR-ONBOARD-03·05)', () async {
      final w = _World(entries());
      await w.repo.saveProfile(Profile(visit: VisitExperience.first, onboardedAt: _t0));
      expect(await w.setVisit(VisitExperience.repeat), 3); // b0·b1·seen_b(이 테스트에서는 아직 안 봄)
      expect(await w.repo.profile(), Profile(visit: VisitExperience.repeat, onboardedAt: _t0));
      expect(await w.setVisit(VisitExperience.once), 0);
      expect((await w.repo.state('b0'))!.phase, SrsPhase.review); // 되돌리지 않는다
    });

    test('CompleteOnboarding: 건너뛰면 답은 null(once로 동작)', () async {
      final w = _World(entries());
      await w.completeOnboarding(null);
      expect(await w.repo.profile(), Profile(onboardedAt: _t0));
      expect(await w.repo.states(), isEmpty);
    });
  });
}

final class _ThrowingScheduler with ReplayByFold implements ReviewScheduler {
  @override
  ReviewState initial(String entryId, DateTime now) => ReviewState(entryId: entryId, phase: SrsPhase.fresh, due: now);

  @override
  ReviewState next(ReviewState s, Rating r, DateTime now) => throw StateError('scheduler down');

  @override
  ReviewState assumeKnown(String entryId, DateTime now, Duration interval) => throw StateError('scheduler down');
}
