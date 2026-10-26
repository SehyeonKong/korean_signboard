import 'package:flutter/foundation.dart';
import 'package:ganpan_core/ganpan_core.dart';

import 'file_pack_store.dart';
import 'pack_dictionary_repository.dart';
import 'pack_reader.dart';

/// 앱 시작 때 콘텐츠 팩 준비(설계서 6.5): 내려받은 팩이 있으면 그걸로 사전을 바꾸고, 팩 교체 뒤 처리(보관·다시 매칭)를
/// 한 번 돌린 다음, 하루 1회 동기화. 새 팩을 설치하면 사전을 바꾸고 노선까지 맞춘다. 실패해도 앱은 계속.
final class ContentPackBoot {
  ContentPackBoot({
    required this.dictionary,
    required this.store,
    required this.bundled,
    required this.after,
    this.sync,
  });

  final PackDictionaryRepository dictionary;
  final FilePackStore store;
  final PackReader bundled;
  final AfterPackChange after;

  /// 원격 주소가 없으면(PACK_BASE_URL 없이 빌드) null → 동기화 안 함.
  final SyncContentPack? sync;

  Future<void> run() async {
    try {
      await _activate();
      await after();
      final s = sync;
      if (s == null) return;
      final r = await s();
      if (kDebugMode) debugPrint('[pack] sync: ${r.runtimeType}${r is SyncFailed ? ' ${r.error}' : ''}');
      if (r is Installed) {
        final previous = await dictionary.stops();
        await _activate();
        await after(previousStops: previous);
      }
    } on Object catch (e) {
      if (kDebugMode) debugPrint('[pack] boot failed: $e');
    }
  }

  /// 활성 팩으로 사전을 바꾼다. 읽을 수 없으면 내장 팩으로 되돌린다.
  Future<void> _activate() async {
    final dir = await store.activeDir();
    if (dir == null) return;
    final v = await store.activeVersion();
    dictionary.switchTo(OverlayPackReader(dir, bundled), v);
    try {
      await dictionary.all();
    } on Object {
      await store.rollbackToBundled();
      dictionary.switchTo(bundled, 0);
    }
  }
}
