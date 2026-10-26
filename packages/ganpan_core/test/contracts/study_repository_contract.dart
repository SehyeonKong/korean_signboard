import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

/// StudyRepository 계약. 인메모리 가짜와 Drift 어댑터가 모두 통과해야 한다.
void studyRepositoryContract(String name, Future<StudyRepository> Function() create,
    {Future<void> Function()? tearDownRepo}) {
  group('StudyRepository 계약: $name', () {
    final t0 = DateTime.utc(2026, 10, 21, 9);
    late StudyRepository repo;
    setUp(() async => repo = await create());
    if (tearDownRepo != null) tearDown(tearDownRepo);

    ReviewState st(String id, {int days = 1}) => ReviewState(
          entryId: id,
          phase: SrsPhase.review,
          stability: 3.5,
          difficulty: 5.1,
          due: t0.add(Duration(days: days)),
          reps: 2,
          lapses: 1,
          lastReview: t0,
        );

    test('카드: 없으면 null, upsert 후 읽기, 덮어쓰기', () async {
      expect(await repo.card('bunsik'), isNull);
      final c = StudyCard(entryId: 'bunsik', favorite: true, updatedAt: t0);
      await repo.upsertCard(c);
      expect(await repo.card('bunsik'), c);
      final c2 = c.copyWith(favorite: false, streetAddedAt: () => t0, updatedAt: t0.add(const Duration(minutes: 1)));
      await repo.upsertCard(c2);
      expect(await repo.cards(), {'bunsik': c2});
    });

    test('상태: put·get·전체·삭제', () async {
      await repo.putState(st('a'));
      await repo.putState(st('b', days: 3));
      expect(await repo.state('a'), st('a'));
      expect((await repo.states()).keys.toSet(), {'a', 'b'});
      await repo.deleteState('a');
      expect(await repo.state('a'), isNull);
    });

    test('기록: 추가 순서대로, undone 표시', () async {
      final l1 = ReviewLog(id: 'l1', entryId: 'a', rating: Rating.good, reviewedAt: t0, roundId: 'r1');
      final l2 = ReviewLog(
          id: 'l2', entryId: 'a', rating: Rating.again, reviewedAt: t0.add(const Duration(minutes: 1)), roundId: 'r1');
      await repo.appendLog(l1);
      await repo.appendLog(l2);
      await repo.markLogUndone('l2');
      final logs = await repo.logs('a');
      expect(logs.map((l) => (l.id, l.undone)), [('l1', false), ('l2', true)]);
      expect(logs.first.reviewedAt, t0);
      expect(await repo.logs('b'), isEmpty);
    });

    test('열린 회차: 저장·이어하기·닫기', () async {
      expect(await repo.openRound(), isNull);
      final r = Round.start(id: 'r1', no: 4, stopId: 'incheon', entryIds: ['a', 'b', 'c'])
          .grade(Rating.again, (_) => 0)
          .grade(Rating.good, (_) => 0);
      await repo.saveRound(r);
      final back = (await repo.openRound())!;
      expect((back.id, back.no, back.stopId), ('r1', 4, 'incheon'));
      expect(back.queue, r.queue);
      expect(back.entryIds, ['a', 'b', 'c']);
      expect(back.done, r.done);
      expect(back.firstPass, r.firstPass);
      await repo.closeRound('r1', t0);
      expect(await repo.openRound(), isNull);
    });

    test('여행 진행: 처음엔 null, 정거장 기록 포함 저장', () async {
      expect(await repo.trip(), isNull);
      final t = TripProgress(
        currentStopId: 'myeongdong',
        roundNo: 7,
        completedAt: t0,
        records: {
          'incheon': StopRecord(bestStars: 3, clearedAt: t0, firstSeenAt: t0, visitedAt: t0),
          'new_stop': StopRecord(bestStars: 0, firstSeenAt: t0),
        },
      );
      await repo.saveTrip(t);
      expect(await repo.trip(), t);
    });

    test('프로필: 기본값과 저장', () async {
      expect(await repo.profile(), const Profile());
      final p = Profile(visit: VisitExperience.repeat, onboardedAt: t0);
      await repo.saveProfile(p);
      expect(await repo.profile(), p);
    });

    test('카드 사진: 추가 순, 카드별 묶음, 빼기', () async {
      final a1 = CardImage(entryId: 'a', imageId: 'u1', addedAt: t0);
      final a2 = CardImage(entryId: 'a', imageId: 'u2', addedAt: t0.add(const Duration(minutes: 1)));
      final b1 = CardImage(entryId: 'b', imageId: 'u3', addedAt: t0);
      await repo.addCardImage(a1);
      await repo.addCardImage(b1);
      await repo.addCardImage(a2);
      expect(await repo.cardImages('a'), [a1, a2]);
      expect(await repo.cardImages('z'), isEmpty);
      expect(await repo.allCardImages(), {'a': [a1, a2], 'b': [b1]});
      await repo.removeCardImage('a', 'u1');
      expect(await repo.cardImages('a'), [a2]);
    });

    test('사용자 사진 메타데이터: 저장·읽기·삭제(키워드 상자 포함)', () async {
      const img = ImageAsset(
          id: 'u1', source: ImageSource.user, path: 'user/u1.jpg', keywordBox: NormRect(x: .1, y: .2, w: .3, h: .4));
      expect(await repo.userImage('u1'), isNull);
      await repo.putUserImage(img);
      final back = (await repo.userImage('u1'))!;
      expect((back.id, back.source, back.path, back.keywordBox), (img.id, img.source, img.path, img.keywordBox));
      await repo.deleteUserImage('u1');
      expect(await repo.userImage('u1'), isNull);
    });

    test('우선 큐: 추가 순, 중복 무시, 빼기', () async {
      await repo.addPriority('a', t0);
      await repo.addPriority('b', t0.add(const Duration(minutes: 1)));
      await repo.addPriority('a', t0.add(const Duration(minutes: 2)));
      expect(await repo.priority(), ['a', 'b']);
      await repo.removePriority(['a', 'z']);
      expect(await repo.priority(), ['b']);
    });

    test('퀴즈 기록: 추가 순', () async {
      final q1 = QuizLog(id: 'q1', entryId: 'a', correct: true, answeredAt: t0);
      final q2 = QuizLog(id: 'q2', entryId: 'b', correct: false, answeredAt: t0.add(const Duration(seconds: 5)));
      await repo.appendQuizLog(q1);
      await repo.appendQuizLog(q2);
      expect(await repo.quizLogs(), [q1, q2]);
    });

    test('미등록 간판: 저장 순, 덮어쓰기, 삭제', () async {
      final u1 = UnknownSign(
          id: 'n1', rawText: '행복상회', normalized: '행복상회', machineTranslation: 'Happy shop', mtLocale: 'en', savedAt: t0);
      final u2 = UnknownSign(id: 'n2', rawText: 'ABC', normalized: 'ABC', savedAt: t0.add(const Duration(minutes: 1)));
      await repo.putUnknown(u1);
      await repo.putUnknown(u2);
      expect(await repo.unknowns(), [u1, u2]);
      final m = u1.copyWith(matchedEntryId: () => 'sanghoe', imageId: () => 'u9');
      await repo.putUnknown(m);
      expect(await repo.unknowns(), [m, u2]);
      await repo.deleteUnknown('n2');
      expect(await repo.unknowns(), [m]);
    });

    test('통계: 닫힌 회차(끝까지 마쳤는지)와 카운터', () async {
      final done = Round.start(id: 'r1', no: 1, stopId: 's', entryIds: ['a']).grade(Rating.good, (_) => 0);
      await repo.saveRound(done);
      await repo.closeRound('r1', t0);
      await repo.saveRound(Round.start(id: 'r2', no: 2, stopId: 's', entryIds: ['a', 'b']));
      await repo.closeRound('r2', t0);
      expect(await repo.rounds(), const [
        RoundRecord(id: 'r1', no: 1, completed: true),
        RoundRecord(id: 'r2', no: 2, completed: false),
      ]);
      expect(await repo.counters(), isEmpty);
      await repo.bumpCounter('x');
      await repo.bumpCounter('x', by: 2);
      expect(await repo.counters(), {'x': 3});
    });

    test('transaction: 예외가 나면 그 안의 쓰기를 모두 되돌린다', () async {
      await repo.putState(st('a'));
      await expectLater(
        repo.transaction(() async {
          await repo.putState(st('a', days: 9));
          await repo.appendLog(ReviewLog(id: 'x', entryId: 'a', rating: Rating.good, reviewedAt: t0, roundId: 'r'));
          throw StateError('boom');
        }),
        throwsStateError,
      );
      expect(await repo.state('a'), st('a'));
      expect(await repo.logs('a'), isEmpty);
    });

    test('transaction: 정상이면 결과를 돌려주고 반영한다', () async {
      final v = await repo.transaction(() async {
        await repo.putState(st('a'));
        return 42;
      });
      expect(v, 42);
      expect(await repo.state('a'), isNotNull);
    });
  });
}
