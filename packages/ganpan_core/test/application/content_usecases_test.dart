import 'dart:typed_data';

import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

import '../builders/builders.dart';
import '../fakes/fakes.dart';

final _t0 = DateTime.utc(2026, 11, 1, 9);

Map<String, Object?> _cat(String id, int order) => {
      'id': id,
      'order': order,
      'kind': 'place',
      'essential': false,
      'name': {'en': id},
      'color': {'light': '#0052A4', 'dark': '#6E9EEB'},
    };

SignEntry _e(String id, String cat) => SignEntryBuilder().id(id).keyword('$id간판').category(cat).build();

/// 팩 파일 묶음(상대 경로 → 바이트).
Map<String, Uint8List> _pack(List<SignEntry> entries, {List<String> cats = const ['food', 'medical'], String img = 'A'}) => {
      'entries.json': bytesOf({'entries': [for (final e in entries) e.toJson()]}),
      'categories.json': bytesOf({'categories': [for (final (i, c) in cats.indexed) _cat(c, (i + 1) * 100)]}),
      'stops.json': bytesOf({'regions': <Object>[], 'stops': <Object>[]}),
      'images/a.webp': bytesOf(img),
    };

final class _W {
  _W({Map<String, Uint8List>? bundled, Map<String, Uint8List>? remote, int version = 1})
      : store = InMemoryPackStore(bundled: bundled ?? _pack([_e('bunsik', 'food')])),
        source = FakePackSource(version: version, files: remote ?? _pack([_e('bunsik', 'food'), _e('yakguk', 'medical')]));

  final InMemoryPackStore store;
  final FakePackSource source;
  final settings = InMemorySettingsRepository();
  final net = FixedNetwork(NetworkKind.wifi);
  final clock = MutableClock(_t0);

  SyncContentPack get sync => SyncContentPack(
      source: source, store: store, network: net, settings: settings, clock: clock, appVersion: '1.0.0', locales: const ['en']);
}

void main() {
  group('SyncContentPack', () {
    test('새 버전 → 바뀐 파일만 받아 설치하고 확인 시각을 남긴다(FR-CONTENT-02)', () async {
      final w = _W();
      final r = await w.sync();
      expect(r, isA<Installed>().having((i) => i.version, 'version', 1).having((i) => i.deferred, 'deferred', 0));
      expect(await w.store.activeVersion(), 1);
      expect(await w.store.lastChecked(), _t0);
      // images/a.webp·stops·categories는 내장 팩과 같아 안 받는다
      expect(w.source.fetched, ['v1/entries.json']);
      expect(w.store.activeFiles, containsAll(['entries.json', 'images/a.webp', 'categories.json']));
    });

    test('하루 안에는 다시 확인하지 않는다(force면 확인)', () async {
      final w = _W();
      await w.sync();
      w.clock.advance(const Duration(hours: 23));
      expect(await w.sync(), isA<Skipped>().having((s) => s.reason, 'r', SkipReason.notDue));
      expect(await w.sync(force: true), isA<UpToDate>());
      w.clock.advance(const Duration(hours: 25));
      expect(await w.sync(), isA<UpToDate>());
    });

    test('오프라인이면 건너뛰고 확인 시각도 안 남긴다', () async {
      final w = _W()..net.kind = NetworkKind.none;
      expect(await w.sync(), isA<Skipped>().having((s) => s.reason, 'r', SkipReason.offline));
      expect(await w.store.lastChecked(), isNull);
    });

    test('AC-26: 해시가 틀린 파일이 있으면 이전 팩 유지, 실패 결과', () async {
      final w = _W();
      w.source.corrupt.add('entries.json');
      final r = await w.sync();
      expect(r, isA<SyncFailed>().having((f) => f.error, 'error', contains('해시')));
      expect(await w.store.activeVersion(), 0);
      expect(w.store.installs, 0);
      w.source.corrupt.clear();
      expect(await w.sync(force: true), isA<Installed>());
    });

    test('서버 오류는 실패, minAppVersion이 높으면 건너뜀', () async {
      final w = _W()..source.offline = true;
      expect(await w.sync(), isA<SyncFailed>());
      w.source
        ..offline = false
        ..minAppVersion = '1.1.0';
      expect(await w.sync(force: true), isA<Skipped>().having((s) => s.reason, 'r', SkipReason.appTooOld));
      expect(await w.store.activeVersion(), 0);
    });

    test('의미 규칙에 걸리면(없는 카테고리) 설치하지 않는다', () async {
      final w = _W(remote: _pack([_e('bunsik', 'food'), _e('x', 'nope')]));
      expect(await w.sync(), isA<SyncFailed>().having((f) => f.error, 'error', contains('검증')));
      expect(await w.store.activeVersion(), 0);
    });

    test('데이터 절약 + 모바일 데이터: 사진은 미루고, Wi-Fi에서 채운다(FR-CONTENT-05)', () async {
      final w = _W(remote: _pack([_e('bunsik', 'food'), _e('yakguk', 'medical')], img: 'B'));
      await w.settings.save(const Settings(dataSaver: true));
      w.net.kind = NetworkKind.cellular;
      final r = await w.sync();
      expect(r, isA<Installed>().having((i) => i.deferred, 'deferred', 1));
      expect(w.store.activeFiles, isNot(contains('images/a.webp')));
      expect(await w.sync(force: true), isA<Skipped>().having((s) => s.reason, 'r', SkipReason.waitingForWifi));
      w.net.kind = NetworkKind.wifi;
      expect(await w.sync(force: true), isA<Installed>().having((i) => i.deferred, 'deferred', 0));
      expect(w.store.activeFiles, contains('images/a.webp'));
      expect(await w.sync(force: true), isA<UpToDate>());
    });

    test('데이터 절약이어도 Wi-Fi면 다 받는다', () async {
      final w = _W(remote: _pack([_e('bunsik', 'food')], img: 'C'));
      await w.settings.save(const Settings(dataSaver: true));
      expect(await w.sync(), isA<Installed>().having((i) => i.deferred, 'deferred', 0));
    });
  });

  group('AfterPackChange', () {
    late InMemoryStudyRepository repo;
    late InMemoryDictionary dict;
    late InMemorySettingsRepository settings;
    late AfterPackChange after;
    setUp(() {
      repo = InMemoryStudyRepository();
      dict = InMemoryDictionary(
        entries: [_e('bunsik', 'food'), _e('yakguk', 'medical')],
        categories: CategoryCatalog.fromJson({'categories': [_cat('food', 100), _cat('medical', 200)]}),
      );
      settings = InMemorySettingsRepository();
      final clock = FixedClock(_t0);
      after = AfterPackChange(
        study: repo,
        dictionary: dict,
        settings: settings,
        clock: clock,
        rematch: RematchUnknowns(study: repo, resolver: LocalDictionaryResolver(dict)),
        reconcileTrip: ReconcileTrip(study: repo, dictionary: dict, clock: clock),
      );
    });

    test('AC-27: 빠진 항목의 카드는 보관됨, 기록은 남고 회차에서 빠진다. 돌아오면 복원', () async {
      final log = ReviewLog(id: 'l1', entryId: 'yakguk', rating: Rating.good, reviewedAt: _t0, roundId: 'r');
      await repo.appendLog(log);
      await repo.putState(ReviewState(entryId: 'yakguk', phase: SrsPhase.review, due: _t0));
      await repo.upsertCard(StudyCard(entryId: 'yakguk', favorite: true, updatedAt: _t0));
      await repo.putState(ReviewState(entryId: 'gone', phase: SrsPhase.review, due: _t0));

      dict.replace(entries: [_e('bunsik', 'food')]);
      final r = await after();
      expect((r.archived, r.restored), (2, 0));
      expect((await repo.card('yakguk'))!.archived, isTrue);
      expect((await repo.card('yakguk'))!.favorite, isTrue);
      expect((await repo.card('gone'))!.archived, isTrue);
      expect(await repo.logs('yakguk'), hasLength(1));
      expect(await repo.state('yakguk'), isNotNull);

      dict.replace(entries: [_e('bunsik', 'food'), _e('yakguk', 'medical')]);
      final r2 = await after();
      expect((r2.archived, r2.restored), (0, 1));
      expect((await repo.card('yakguk'))!.studyable, isTrue);
    });

    test('학습 범위의 카테고리가 사라지면 전체로(FR-CAT-05), 미등록 간판 다시 매칭', () async {
      await settings.save(const Settings(studyScope: ScopeCategory('medical')));
      await repo.putUnknown(UnknownSign(id: 'u', rawText: '행복상회', normalized: '행복상회', savedAt: _t0));
      dict.replace(
        entries: [_e('bunsik', 'food'), SignEntryBuilder().id('sanghoe').keyword('상회').category('food').build()],
        categories: CategoryCatalog.fromJson({'categories': [_cat('food', 100)]}),
      );
      final r = await after();
      expect((await settings.load()).studyScope, const ScopeAll());
      expect(r.matched, 1);
    });
  });
}
