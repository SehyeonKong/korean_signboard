import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:ganpan_core/ganpan_core.dart';

import 'database.dart';

/// StudyRepository의 Drift 구현(설계서 6.3). core의 계약 테스트를 그대로 통과한다.
final class DriftStudyRepository implements StudyRepository {
  DriftStudyRepository(this._db);

  final GanpanDatabase _db;

  @override
  Future<T> transaction<T>(Future<T> Function() body) => _db.transaction(body);

  // ---- 카드 ----

  @override
  Future<StudyCard?> card(String entryId) async {
    final row = await (_db.select(_db.cards)..where((t) => t.entryId.equals(entryId))).getSingleOrNull();
    return row == null ? null : _card(row);
  }

  @override
  Future<Map<String, StudyCard>> cards() async =>
      {for (final r in await _db.select(_db.cards).get()) r.entryId: _card(r)};

  @override
  Future<void> upsertCard(StudyCard c) => _db.into(_db.cards).insertOnConflictUpdate(CardsCompanion.insert(
        entryId: c.entryId,
        favorite: Value(c.favorite),
        inDeck: Value(c.inDeck),
        archived: Value(c.archived),
        streetAddedAt: Value(c.streetAddedAt),
        updatedAt: c.updatedAt,
      ));

  static StudyCard _card(CardRow r) => StudyCard(
        entryId: r.entryId,
        favorite: r.favorite,
        inDeck: r.inDeck,
        archived: r.archived,
        streetAddedAt: r.streetAddedAt,
        updatedAt: r.updatedAt,
      );

  // ---- 복습 상태 ----

  @override
  Future<ReviewState?> state(String entryId) async {
    final row =
        await (_db.select(_db.reviewStates)..where((t) => t.entryId.equals(entryId))).getSingleOrNull();
    return row == null ? null : _state(row);
  }

  @override
  Future<Map<String, ReviewState>> states() async =>
      {for (final r in await _db.select(_db.reviewStates).get()) r.entryId: _state(r)};

  @override
  Future<void> putState(ReviewState s) =>
      _db.into(_db.reviewStates).insertOnConflictUpdate(ReviewStatesCompanion.insert(
        entryId: s.entryId,
        phase: s.phase.name,
        stability: Value(s.stability),
        difficulty: Value(s.difficulty),
        step: Value(s.step),
        due: s.due,
        reps: s.reps,
        lapses: s.lapses,
        lastReview: Value(s.lastReview),
      ));

  @override
  Future<void> deleteState(String entryId) =>
      (_db.delete(_db.reviewStates)..where((t) => t.entryId.equals(entryId))).go();

  static ReviewState _state(ReviewStateRow r) => ReviewState(
        entryId: r.entryId,
        phase: SrsPhase.values.byName(r.phase),
        stability: r.stability,
        difficulty: r.difficulty,
        step: r.step,
        due: r.due,
        reps: r.reps,
        lapses: r.lapses,
        lastReview: r.lastReview,
      );

  // ---- 복습 기록 ----

  @override
  Future<void> appendLog(ReviewLog l) => _db.into(_db.reviewLogs).insert(ReviewLogsCompanion.insert(
        id: l.id,
        entryId: l.entryId,
        rating: l.rating.name,
        reviewedAt: l.reviewedAt,
        roundId: l.roundId,
        undone: Value(l.undone),
      ));

  @override
  Future<void> markLogUndone(String logId) => (_db.update(_db.reviewLogs)..where((t) => t.id.equals(logId)))
      .write(const ReviewLogsCompanion(undone: Value(true)));

  @override
  Future<List<ReviewLog>> logs(String entryId) async {
    final rows = await (_db.select(_db.reviewLogs)
          ..where((t) => t.entryId.equals(entryId))
          ..orderBy([(t) => OrderingTerm.asc(t.seq)]))
        .get();
    return [
      for (final r in rows)
        ReviewLog(
          id: r.id,
          entryId: r.entryId,
          rating: Rating.values.byName(r.rating),
          reviewedAt: r.reviewedAt,
          roundId: r.roundId,
          undone: r.undone,
        ),
    ];
  }

  // ---- 회차 ----

  @override
  Future<void> saveRound(Round r) async {
    final existing = await (_db.select(_db.sessions)..where((t) => t.id.equals(r.id))).getSingleOrNull();
    await _db.into(_db.sessions).insertOnConflictUpdate(SessionsCompanion.insert(
          id: r.id,
          roundNo: r.no,
          stopId: r.stopId,
          // 시작 시각은 정렬용 기록이라 어댑터가 정한다(도메인 규칙에 쓰지 않음)
          startedAt: existing?.startedAt ?? DateTime.now().toUtc(),
          queue: jsonEncode(r.queue),
          entryIds: jsonEncode(r.entryIds),
          done: jsonEncode(r.done.toList()),
          firstPass: jsonEncode({for (final e in r.firstPass.entries) e.key: e.value.name}),
        ));
  }

  @override
  Future<Round?> openRound() async {
    final row = await (_db.select(_db.sessions)
          ..where((t) => t.finishedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
          ..limit(1))
        .getSingleOrNull();
    if (row == null) return null;
    List<String> strings(String json) => (jsonDecode(json) as List<Object?>).cast<String>();
    return Round.restore(
      id: row.id,
      no: row.roundNo,
      stopId: row.stopId,
      queue: strings(row.queue),
      entryIds: strings(row.entryIds),
      done: strings(row.done).toSet(),
      firstPass: {
        for (final e in (jsonDecode(row.firstPass) as Map<String, Object?>).entries)
          e.key: Rating.values.byName(e.value! as String),
      },
    );
  }

  @override
  Future<void> closeRound(String roundId, DateTime at) =>
      (_db.update(_db.sessions)..where((t) => t.id.equals(roundId))).write(SessionsCompanion(finishedAt: Value(at)));

  // ---- 여행 ----

  @override
  Future<TripProgress?> trip() async {
    final row = await (_db.select(_db.trip)..where((t) => t.id.equals(1))).getSingleOrNull();
    if (row == null) return null;
    final records = await _db.select(_db.stopProgress).get();
    return TripProgress(
      currentStopId: row.currentStopId,
      roundNo: row.roundNo,
      completedAt: row.completedAt,
      records: {
        for (final r in records)
          r.stopId: StopRecord(
            bestStars: r.bestStars,
            clearedAt: r.clearedAt,
            firstSeenAt: r.firstSeenAt,
            visitedAt: r.visitedAt,
          ),
      },
    );
  }

  @override
  Future<void> saveTrip(TripProgress t) => _db.transaction(() async {
        await _db.into(_db.trip).insertOnConflictUpdate(TripCompanion.insert(
              id: const Value(1),
              currentStopId: t.currentStopId,
              roundNo: t.roundNo,
              completedAt: Value(t.completedAt),
            ));
        // 기록은 지우지 않는다(팩에서 빠진 정거장도 보관, FR-ROUTE-13).
        for (final MapEntry(key: id, value: r) in t.records.entries) {
          await _db.into(_db.stopProgress).insertOnConflictUpdate(StopProgressCompanion.insert(
                stopId: id,
                bestStars: r.bestStars,
                clearedAt: Value(r.clearedAt),
                firstSeenAt: r.firstSeenAt,
                visitedAt: Value(r.visitedAt),
              ));
        }
      });

  // ---- 프로필 ----

  @override
  Future<Profile> profile() async {
    final row = await (_db.select(_db.profileTable)..where((t) => t.id.equals(1))).getSingleOrNull();
    if (row == null) return const Profile();
    return Profile(
      visit: row.visitExperience == null ? null : VisitExperience.values.byName(row.visitExperience!),
      onboardedAt: row.onboardedAt,
    );
  }

  @override
  Future<void> saveProfile(Profile p) => _db.into(_db.profileTable).insertOnConflictUpdate(
        ProfileTableCompanion.insert(
          id: const Value(1),
          visitExperience: Value(p.visit?.name),
          onboardedAt: Value(p.onboardedAt),
        ),
      );
}
