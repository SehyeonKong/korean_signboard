import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

/// DateTime ↔ UTC 마이크로초. Drift 기본(초 단위, 로컬 시간)은 정밀도와 UTC를 잃는다.
class UtcMicros extends TypeConverter<DateTime, int> {
  const UtcMicros();

  @override
  DateTime fromSql(int fromDb) => DateTime.fromMicrosecondsSinceEpoch(fromDb, isUtc: true);

  @override
  int toSql(DateTime value) => value.toUtc().microsecondsSinceEpoch;
}

/// PRD 7.3 cards. 행은 지연 생성한다.
@DataClassName('CardRow')
class Cards extends Table {
  TextColumn get entryId => text()();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  BoolColumn get inDeck => boolean().withDefault(const Constant(true))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  IntColumn get streetAddedAt => integer().map(const UtcMicros()).nullable()();
  IntColumn get updatedAt => integer().map(const UtcMicros())();

  @override
  Set<Column<Object>> get primaryKey => {entryId};
}

@DataClassName('ReviewStateRow')
class ReviewStates extends Table {
  TextColumn get entryId => text()();
  TextColumn get phase => text()();
  RealColumn get stability => real().nullable()();
  RealColumn get difficulty => real().nullable()();
  IntColumn get step => integer().nullable()();
  IntColumn get due => integer().map(const UtcMicros())();
  IntColumn get reps => integer()();
  IntColumn get lapses => integer()();
  IntColumn get lastReview => integer().map(const UtcMicros()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {entryId};
}

/// 추가 전용. seq로 추가 순서를 지킨다.
@DataClassName('ReviewLogRow')
class ReviewLogs extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get id => text().unique()();
  TextColumn get entryId => text()();
  TextColumn get rating => text()();
  IntColumn get reviewedAt => integer().map(const UtcMicros())();
  TextColumn get roundId => text()();
  BoolColumn get undone => boolean().withDefault(const Constant(false))();
}

/// 회차(PRD 7.3 sessions). finishedAt이 null이면 열린 회차.
@DataClassName('SessionRow')
class Sessions extends Table {
  TextColumn get id => text()();
  IntColumn get roundNo => integer()();
  TextColumn get stopId => text()();
  IntColumn get startedAt => integer().map(const UtcMicros())();
  TextColumn get queue => text()(); // JSON 배열
  TextColumn get entryIds => text()(); // JSON 배열
  TextColumn get done => text()(); // JSON 배열
  TextColumn get firstPass => text()(); // JSON 객체 entryId → again|good
  IntColumn get finishedAt => integer().map(const UtcMicros()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// 한 행(id = 1).
@DataClassName('TripRow')
class Trip extends Table {
  IntColumn get id => integer()();
  TextColumn get currentStopId => text()();
  IntColumn get roundNo => integer()();
  IntColumn get completedAt => integer().map(const UtcMicros()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('StopProgressRow')
class StopProgress extends Table {
  TextColumn get stopId => text()();
  IntColumn get bestStars => integer()();
  IntColumn get clearedAt => integer().map(const UtcMicros()).nullable()();
  IntColumn get firstSeenAt => integer().map(const UtcMicros())();
  IntColumn get visitedAt => integer().map(const UtcMicros()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {stopId};
}

/// 한 행(id = 1).
@DataClassName('ProfileRow')
class ProfileTable extends Table {
  @override
  String get tableName => 'profile';

  IntColumn get id => integer()();
  TextColumn get visitExperience => text().nullable()();
  IntColumn get onboardedAt => integer().map(const UtcMicros()).nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// 설정 키-값.
@DataClassName('SettingRow')
class SettingsTable extends Table {
  @override
  String get tableName => 'settings';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// 카드 1 : 사진 N(PRD 7.3 card_images, v2). seq로 추가 순서를 지킨다.
@DataClassName('CardImageRow')
class CardImages extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get entryId => text()();
  TextColumn get imageId => text()();
  IntColumn get addedAt => integer().map(const UtcMicros())();
}

/// 사용자 사진 메타데이터(PRD 7.3 image_assets, v2). 팩 사진은 팩에 있다.
@DataClassName('ImageAssetRow')
class ImageAssets extends Table {
  TextColumn get id => text()();
  TextColumn get source => text()();
  TextColumn get license => text().nullable()();
  TextColumn get author => text().nullable()();
  TextColumn get sourceUrl => text().nullable()();
  TextColumn get attribution => text().nullable()();
  TextColumn get keywordBox => text().nullable()(); // JSON {x,y,w,h}
  TextColumn get path => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// 다음 회차 맨 앞에 둘 카드(FR-SRS-04, v2).
@DataClassName('PriorityRow')
class PriorityQueue extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get entryId => text().unique()();
  IntColumn get addedAt => integer().map(const UtcMicros())();
}

/// 퀴즈 답(통계 전용, v2).
@DataClassName('QuizLogRow')
class QuizLogs extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get id => text().unique()();
  TextColumn get entryId => text()();
  BoolColumn get correct => boolean()();
  IntColumn get answeredAt => integer().map(const UtcMicros())();
}

/// 사전에 없는 간판(PRD 7.3 unknown_signs, v2).
@DataClassName('UnknownSignRow')
class UnknownSigns extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get id => text().unique()();
  TextColumn get rawText => text()();
  TextColumn get normalized => text()();
  TextColumn get machineTranslation => text().nullable()();
  TextColumn get mtLocale => text().nullable()();
  TextColumn get imageId => text().nullable()();
  IntColumn get savedAt => integer().map(const UtcMicros())();
  TextColumn get matchedEntryId => text().nullable()();
}

/// 기기 안 통계 카운터(v3, PRD 1.5 KPI).
@DataClassName('CounterRow')
class Counters extends Table {
  TextColumn get key => text()();
  IntColumn get value => integer()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(tables: [
  Cards,
  ReviewStates,
  ReviewLogs,
  Sessions,
  Trip,
  StopProgress,
  ProfileTable,
  SettingsTable,
  CardImages,
  ImageAssets,
  PriorityQueue,
  QuizLogs,
  UnknownSigns,
  Counters,
])
class GanpanDatabase extends _$GanpanDatabase {
  GanpanDatabase(super.e);

  /// `<appDocuments>/db/ganpan.sqlite`(설계서 6.3, 백업 규칙이 db/를 통째로 포함).
  factory GanpanDatabase.open() => GanpanDatabase(
        driftDatabase(
          name: 'ganpan',
          native: DriftNativeOptions(
            databasePath: () async {
              final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/db');
              await dir.create(recursive: true);
              return '${dir.path}/ganpan.sqlite';
            },
          ),
        ),
      );

  /// v1: M1 학습. v2: M3 사진·우선 큐·퀴즈·미등록 간판. v3: 통계 카운터.
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            for (final TableInfo<Table, Object?> t in [cardImages, imageAssets, priorityQueue, quizLogs, unknownSigns]) {
              await m.createTable(t);
            }
          }
          if (from < 3) await m.createTable(counters);
        },
      );
}
