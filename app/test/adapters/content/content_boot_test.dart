import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/adapters/content/content_boot.dart';
import 'package:ganpan/adapters/content/file_pack_store.dart';
import 'package:ganpan/adapters/content/pack_dictionary_repository.dart';
import 'package:ganpan/adapters/content/pack_reader.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../../../packages/ganpan_core/test/fakes/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tmp;
  late FilePackStore store;
  late PackDictionaryRepository dict;
  late InMemoryStudyRepository study;
  final bundled = BundledPackReader();

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('boot');
    store = FilePackStore(() async => Directory('${tmp.path}/packs'), AssetBundledPackFiles());
    dict = PackDictionaryRepository(bundled);
    study = InMemoryStudyRepository();
  });
  tearDown(() => tmp.delete(recursive: true));

  ContentPackBoot boot() {
    final clock = FixedClock(DateTime.utc(2026, 11));
    final settings = InMemorySettingsRepository();
    return ContentPackBoot(
      dictionary: dict,
      store: store,
      bundled: bundled,
      after: AfterPackChange(
        study: study,
        dictionary: dict,
        settings: settings,
        clock: clock,
        rematch: RematchUnknowns(study: study, resolver: LocalDictionaryResolver(dict)),
        reconcileTrip: ReconcileTrip(study: study, dictionary: dict, clock: clock),
      ),
    );
  }

  Future<void> installEntries(Uint8List entries) async {
    final m = PackManifest(packId: 'core', version: 1, minAppVersion: '0.1.0', locales: const ['en'], files: [
      PackFile(path: 'v1/entries.json', sha256: Sha256.hex(entries), bytes: entries.length),
    ]);
    await store.install(m, {'entries.json': entries});
  }

  test('내려받은 팩(항목 하나 뺌)으로 사전을 바꾸고 그 카드는 보관된다, 나머지 파일은 내장 팩에서', () async {
    final raw = jsonDecode((await bundled.readText('entries.json'))!) as Map<String, Object?>;
    final all = (raw['entries']! as List).cast<Map<String, Object?>>();
    final dropped = all.firstWhere((e) => e['id'] == 'yakguk');
    await study.upsertCard(StudyCard(entryId: 'yakguk', favorite: true, updatedAt: DateTime.utc(2026)));
    await installEntries(Uint8List.fromList(utf8.encode(jsonEncode({...raw, 'entries': [...all]..remove(dropped)}))));

    await boot().run();
    expect(await dict.byId('yakguk'), isNull);
    expect((await dict.all()).length, all.length - 1);
    expect((await dict.categories()).ordered, isNotEmpty, reason: 'categories.json은 내장 팩에서');
    expect((await study.card('yakguk'))!.archived, isTrue);
  });

  test('내려받은 팩을 읽을 수 없으면 내장 팩으로 되돌린다', () async {
    await installEntries(Uint8List.fromList(utf8.encode('not json')));
    await boot().run();
    expect(await store.activeVersion(), 0);
    expect(await dict.byId('yakguk'), isNotNull);
  });
}
