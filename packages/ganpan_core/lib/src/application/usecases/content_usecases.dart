import 'dart:convert';
import 'dart:typed_data';

import '../../domain/common/sha256.dart';
import '../../domain/content/pack_manifest.dart';
import '../../domain/content/pack_validator.dart';
import '../../domain/dictionary/category.dart';
import '../../domain/dictionary/sign_entry.dart';
import '../../domain/study/study_card.dart';
import '../../domain/study/study_scope.dart';
import '../../domain/trip/stop.dart';
import '../ports/content_pack.dart';
import '../ports/dictionary_repository.dart';
import '../ports/settings_repository.dart';
import '../ports/study_repository.dart';
import '../ports/system.dart';
import 'trip_usecases.dart';
import 'unknown_usecases.dart';

/// 팩 동기화 결과(설계서 5장).
sealed class PackSyncResult {
  const PackSyncResult();
}

final class UpToDate extends PackSyncResult {
  const UpToDate(this.version);
  final int version;
}

/// [deferred] = 데이터 절약으로 미룬 사진·음성 수.
final class Installed extends PackSyncResult {
  const Installed(this.version, {this.deferred = 0});
  final int version;
  final int deferred;
}

enum SkipReason { notDue, offline, appTooOld, waitingForWifi }

final class Skipped extends PackSyncResult {
  const Skipped(this.reason);
  final SkipReason reason;
}

/// 받거나 검증하다 실패. 이전 팩은 그대로다(FR-CONTENT-03).
final class SyncFailed extends PackSyncResult {
  const SyncFailed(this.error);
  final String error;
}

/// 하루 1회 manifest 확인 → 새 버전(또는 미룬 사진)이 있으면 받아 SHA-256·크기·의미 규칙을 확인하고 원자적으로 설치한다
/// (FR-CONTENT-02·03·05). 설치 뒤 사전 다시 읽기와 [AfterPackChange]는 호출한 쪽(앱 조립)이 한다.
final class SyncContentPack {
  const SyncContentPack({
    required this.source,
    required this.store,
    required this.network,
    required this.settings,
    required this.clock,
    required this.appVersion,
    this.locales = const ['en', 'zh-Hans'],
  });

  static const interval = Duration(hours: 24);

  final ContentPackSource source;
  final PackStore store;
  final NetworkStatus network;
  final SettingsRepository settings;
  final Clock clock;
  final String appVersion;
  final List<String> locales;

  Future<PackSyncResult> call({bool force = false}) async {
    final now = clock.now();
    final last = await store.lastChecked();
    if (!force && last != null && now.difference(last) < interval) return const Skipped(SkipReason.notDue);
    final net = await network.current();
    if (net == NetworkKind.none) return const Skipped(SkipReason.offline);

    final PackManifest m;
    try {
      m = await source.fetchManifest();
    } on FormatException catch (e) {
      await store.setLastChecked(now);
      return SyncFailed('manifest: ${e.message}');
    } catch (e) {
      return SyncFailed('manifest: $e');
    }
    await store.setLastChecked(now);

    final active = await store.activeVersion();
    if (m.version < active) return UpToDate(active);
    if (compareSemver(m.minAppVersion, appVersion) > 0) return const Skipped(SkipReason.appTooOld);

    final need = [
      for (final f in m.files)
        if (!await store.has(m.relative(f), f.sha256)) f,
    ];
    if (m.version == active && need.isEmpty) return UpToDate(active);
    final saver = (await settings.load()).dataSaver && net != NetworkKind.wifi;
    final fetch = [for (final f in need) if (!saver || !PackManifest.isMedia(m.relative(f))) f];
    final deferred = need.length - fetch.length;
    if (m.version == active && fetch.isEmpty) return const Skipped(SkipReason.waitingForWifi);

    final files = <String, Uint8List>{};
    for (final f in fetch) {
      final Uint8List bytes;
      try {
        bytes = await source.fetchFile(f.path);
      } catch (e) {
        return SyncFailed('${f.path}: $e');
      }
      if (bytes.length != f.bytes || Sha256.hex(bytes) != f.sha256) return SyncFailed('${f.path}: 해시 불일치');
      files[m.relative(f)] = bytes;
    }

    final problem = await _validate(files);
    if (problem != null) return SyncFailed(problem);
    try {
      await store.install(m, files);
    } catch (e) {
      return SyncFailed('install: $e');
    }
    return Installed(m.version, deferred: deferred);
  }

  /// 새 entries·categories·stops로 의미 규칙 검사(설계서 3.7). 바뀌지 않은 파일은 지금 팩에서 읽는다.
  Future<String?> _validate(Map<String, Uint8List> files) async {
    Future<Map<String, Object?>?> json(String rel) async {
      final b = files[rel] ?? await store.read(rel);
      return b == null ? null : jsonDecode(utf8.decode(b)) as Map<String, Object?>;
    }

    try {
      final entries = [
        for (final e in ((await json('entries.json'))?['entries'] as List<Object?>?) ?? const [])
          SignEntry.fromJson(e! as Map<String, Object?>),
      ];
      if (entries.isEmpty) return 'entries.json이 비었다';
      final cat = await json('categories.json');
      final stopsJson = await json('stops.json');
      final stops = stopsJson == null ? StopCatalog(regions: const [], stops: const []) : StopCatalog.fromJson(stopsJson);
      final errors = [
        for (final i in PackValidator.validate(
          entries: entries,
          categories: cat == null ? const [] : CategoryCatalog.fromJson(cat).ordered,
          regions: stops.regions,
          stops: stops.ordered,
          locales: locales,
        ))
          if (i.level == IssueLevel.error) i,
      ];
      return errors.isEmpty ? null : '팩 검증 실패: ${errors.take(3).join('; ')}';
    } on Object catch (e) {
      return '팩 형식: $e';
    }
  }
}

/// 팩 교체 뒤 한 번(FR-CONTENT-04, FR-CAT-05, FR-ROUTE-12·13, FR-DECK-07). 앱 시작 때도 돌려 앱 업데이트로
/// 내장 팩이 바뀐 경우를 잡는다.
final class AfterPackChange {
  const AfterPackChange({
    required this.study,
    required this.dictionary,
    required this.settings,
    required this.clock,
    required this.rematch,
    required this.reconcileTrip,
  });

  final StudyRepository study;
  final DictionaryRepository dictionary;
  final SettingsRepository settings;
  final Clock clock;
  final RematchUnknowns rematch;
  final ReconcileTrip reconcileTrip;

  /// [previousStops]가 있으면 노선도 맞춘다(팩을 바꿨을 때만).
  Future<({int archived, int restored, int matched})> call({StopCatalog? previousStops}) async {
    final entries = await dictionary.all();
    final ids = {for (final e in entries) e.id};
    final now = clock.now();
    var archived = 0, restored = 0;
    await study.transaction(() async {
      final cards = await study.cards();
      for (final c in cards.values) {
        final present = ids.contains(c.entryId);
        if (!present && !c.archived) {
          await study.upsertCard(c.copyWith(archived: true, updatedAt: now));
          archived++;
        } else if (present && c.archived) {
          await study.upsertCard(c.copyWith(archived: false, updatedAt: now));
          restored++;
        }
      }
      // 카드 행 없이 복습 상태만 있는 항목도 보관 표시를 남긴다(기록 보존)
      for (final id in (await study.states()).keys) {
        if (!ids.contains(id) && !cards.containsKey(id)) {
          await study.upsertCard(StudyCard(entryId: id, archived: true, updatedAt: now));
          archived++;
        }
      }
    });
    final s = await settings.load();
    if (s.studyScope case ScopeCategory(:final categoryId)) {
      if ((await dictionary.categories()).byId(categoryId) == null) {
        await settings.save(s.copyWith(studyScope: const ScopeAll()));
      }
    }
    if (previousStops != null) await reconcileTrip(previous: previousStops);
    return (archived: archived, restored: restored, matched: await rematch());
  }
}
