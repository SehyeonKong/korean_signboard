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

  // ---- 덱·사진 ----

  @override
  Future<List<CardImage>> cardImages(String entryId) async {
    final rows = await (_db.select(_db.cardImages)
          ..where((t) => t.entryId.equals(entryId))
          ..orderBy([(t) => OrderingTerm.asc(t.seq)]))
        .get();
    return [for (final r in rows) _cardImage(r)];
  }

  @override
  Future<Map<String, List<CardImage>>> allCardImages() async {
    final rows = await (_db.select(_db.cardImages)..orderBy([(t) => OrderingTerm.asc(t.seq)])).get();
    final out = <String, List<CardImage>>{};
    for (final r in rows) {
      (out[r.entryId] ??= []).add(_cardImage(r));
    }
    return out;
  }

  static CardImage _cardImage(CardImageRow r) => CardImage(entryId: r.entryId, imageId: r.imageId, addedAt: r.addedAt);

  @override
  Future<void> addCardImage(CardImage i) => _db
      .into(_db.cardImages)
      .insert(CardImagesCompanion.insert(entryId: i.entryId, imageId: i.imageId, addedAt: i.addedAt));

  @override
  Future<void> removeCardImage(String entryId, String imageId) =>
      (_db.delete(_db.cardImages)..where((t) => t.entryId.equals(entryId) & t.imageId.equals(imageId))).go();

  @override
  Future<ImageAsset?> userImage(String id) async {
    final r = await (_db.select(_db.imageAssets)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (r == null) return null;
    return ImageAsset(
      id: r.id,
      source: ImageSource.values.byName(r.source),
      license: r.license,
      author: r.author,
      sourceUrl: r.sourceUrl,
      attribution: r.attribution,
      keywordBox: r.keywordBox == null ? null : NormRect.fromJson(jsonDecode(r.keywordBox!) as Map<String, Object?>),
      path: r.path,
    );
  }

  @override
  Future<void> putUserImage(ImageAsset a) => _db.into(_db.imageAssets).insertOnConflictUpdate(
        ImageAssetsCompanion.insert(
          id: a.id,
          source: a.source.name,
          license: Value(a.license),
          author: Value(a.author),
          sourceUrl: Value(a.sourceUrl),
          attribution: Value(a.attribution),
          keywordBox: Value(a.keywordBox == null ? null : jsonEncode(a.keywordBox!.toJson())),
          path: a.path,
        ),
      );

  @override
  Future<void> deleteUserImage(String id) => (_db.delete(_db.imageAssets)..where((t) => t.id.equals(id))).go();

  @override
  Future<List<String>> priority() async {
    final rows = await (_db.select(_db.priorityQueue)..orderBy([(t) => OrderingTerm.asc(t.seq)])).get();
    return [for (final r in rows) r.entryId];
  }

  @override
  Future<void> addPriority(String entryId, DateTime at) => _db
      .into(_db.priorityQueue)
      .insert(PriorityQueueCompanion.insert(entryId: entryId, addedAt: at), mode: InsertMode.insertOrIgnore);

  @override
  Future<void> removePriority(Iterable<String> entryIds) =>
      (_db.delete(_db.priorityQueue)..where((t) => t.entryId.isIn(entryIds))).go();

  // ---- 퀴즈·미등록 간판 ----

  @override
  Future<void> appendQuizLog(QuizLog l) => _db.into(_db.quizLogs).insert(
      QuizLogsCompanion.insert(id: l.id, entryId: l.entryId, correct: l.correct, answeredAt: l.answeredAt));

  @override
  Future<List<QuizLog>> quizLogs() async {
    final rows = await (_db.select(_db.quizLogs)..orderBy([(t) => OrderingTerm.asc(t.seq)])).get();
    return [
      for (final r in rows) QuizLog(id: r.id, entryId: r.entryId, correct: r.correct, answeredAt: r.answeredAt),
    ];
  }

  @override
  Future<void> putUnknown(UnknownSign u) async {
    final row = UnknownSignsCompanion(
      id: Value(u.id),
      rawText: Value(u.rawText),
      normalized: Value(u.normalized),
      machineTranslation: Value(u.machineTranslation),
      mtLocale: Value(u.mtLocale),
      imageId: Value(u.imageId),
      savedAt: Value(u.savedAt),
      matchedEntryId: Value(u.matchedEntryId),
    );
    // 덮어쓸 때 seq(저장 순서)는 그대로 둔다.
    final n = await (_db.update(_db.unknownSigns)..where((t) => t.id.equals(u.id))).write(row);
    if (n == 0) await _db.into(_db.unknownSigns).insert(row);
  }

  @override
  Future<List<UnknownSign>> unknowns() async {
    final rows = await (_db.select(_db.unknownSigns)..orderBy([(t) => OrderingTerm.asc(t.seq)])).get();
    return [
      for (final r in rows)
        UnknownSign(
          id: r.id,
          rawText: r.rawText,
          normalized: r.normalized,
          machineTranslation: r.machineTranslation,
          mtLocale: r.mtLocale,
          imageId: r.imageId,
          savedAt: r.savedAt,
          matchedEntryId: r.matchedEntryId,
        ),
    ];
  }

  @override
  Future<void> deleteUnknown(String id) => (_db.delete(_db.unknownSigns)..where((t) => t.id.equals(id))).go();

  // ---- 통계 ----

  @override
  Future<List<RoundRecord>> rounds() async {
    final rows = await (_db.select(_db.sessions)
          ..where((t) => t.finishedAt.isNotNull())
          ..orderBy([(t) => OrderingTerm.asc(t.roundNo), (t) => OrderingTerm.asc(t.startedAt)]))
        .get();
    return [
      for (final r in rows)
        RoundRecord(id: r.id, no: r.roundNo, completed: (jsonDecode(r.queue) as List<Object?>).isEmpty),
    ];
  }

  @override
  Future<void> bumpCounter(String key, {int by = 1}) => _db.customStatement(
        'INSERT INTO counters ("key", value) VALUES (?, ?) ON CONFLICT("key") DO UPDATE SET value = value + excluded.value',
        [key, by],
      );

  @override
  Future<Map<String, int>> counters() async =>
      {for (final r in await _db.select(_db.counters).get()) r.key: r.value};
}
