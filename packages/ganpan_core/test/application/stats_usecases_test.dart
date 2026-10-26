import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

import '../fakes/fakes.dart';

void main() {
  test('ExportStats: 회차 완료율·다시 비율·카메라 추가 비율·퀴즈', () async {
    final repo = InMemoryStudyRepository();
    final t0 = DateTime.utc(2026, 11, 2);
    await repo.saveRound(Round.start(id: 'r1', no: 1, stopId: 's', entryIds: ['a']).grade(Rating.good, (_) => 0));
    await repo.closeRound('r1', t0);
    await repo.saveRound(Round.start(id: 'r2', no: 2, stopId: 's', entryIds: ['a', 'b']));
    await repo.closeRound('r2', t0);
    await repo.putState(ReviewState(entryId: 'a', phase: SrsPhase.review, due: t0));
    for (final (i, r) in [Rating.again, Rating.good, Rating.good].indexed) {
      await repo.appendLog(ReviewLog(id: 'l$i', entryId: 'a', rating: r, reviewedAt: t0, roundId: 'r1'));
    }
    await repo.appendLog(ReviewLog(id: 'lu', entryId: 'a', rating: Rating.again, reviewedAt: t0, roundId: 'r1', undone: true));
    await repo.upsertCard(StudyCard(entryId: 'a', favorite: true, streetAddedAt: t0, updatedAt: t0));
    await repo.bumpCounter(StatCounters.cameraDetailOpened, by: 4);
    await repo.bumpCounter(StatCounters.cameraAdded);
    await repo.appendQuizLog(QuizLog(id: 'q', entryId: 'a', correct: true, answeredAt: t0));

    final j = await ExportStats(study: repo, clock: FixedClock(t0), appVersion: '0.1.0')();
    expect(j['rounds'], {'closed': 2, 'completed': 1, 'completionRate': 0.5});
    expect(j['reviews'], {'total': 3, 'again': 1, 'againRate': 0.333});
    expect(j['camera'], {'detailOpened': 4, 'added': 1, 'addRate': 0.25});
    expect(j['quiz'], {'answered': 1, 'correct': 1});
    expect((j['cards']! as Map)['myStreet'], 1);
    expect(j['exportedAt'], '2026-11-02T00:00:00.000Z');
  });
}
