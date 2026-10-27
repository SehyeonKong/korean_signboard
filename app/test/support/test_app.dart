import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/adapters/content/pack_dictionary_repository.dart';
import 'package:ganpan/adapters/content/pack_reader.dart';
import 'package:ganpan/adapters/voice/voice_adapters.dart';
import 'package:ganpan/ui/app.dart';
import 'package:ganpan/ui/providers.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../../packages/ganpan_core/test/fakes/fakes.dart';
import 'camera_fakes.dart';

/// 실제 팩에서 [ids] 항목만 보이게 한다(사진·카테고리·정거장은 그대로).
final class SubsetDictionary implements DictionaryRepository {
  SubsetDictionary(this._inner, this.ids);

  final PackDictionaryRepository _inner;
  final List<String> ids;

  @override
  Future<List<SignEntry>> all() async {
    final all = {for (final e in await _inner.all()) e.id: e};
    return [for (final id in ids) all[id]!];
  }

  @override
  Future<SignEntry?> byId(String id) async => ids.contains(id) ? _inner.byId(id) : null;

  @override
  Future<CategoryCatalog> categories() => _inner.categories();

  @override
  Future<StopCatalog> stops() => _inner.stops();

  @override
  Future<ImageAsset?> image(String id) => _inner.image(id);

  @override
  Stream<int> packVersionChanges() => _inner.packVersionChanges();
}

/// 위젯 테스트용 조립: 인메모리 저장소 + 실제 내장 팩 + 고정 시계·난수.
List<Override> testOverrides({
  InMemoryStudyRepository? study,
  InMemorySettingsRepository? settings,
  ThemeMode? themeMode,
  RecordingPlayer? player,
  RecordingTts? tts,
  FakeCameraPermission? cameraPermission,
  FakeCameraFeeds? cameraFeeds,
  FakeRecognizers? recognizers,
  TableTranslator? translator,
  InMemoryImageStore? images,

  /// 첫 실행 안내를 켤지(기본 꺼짐 → 바로 학습 화면).
  bool onboarding = false,

  /// 팩 음성 대신 쓸 것(예: 음성이 없는 팩). 없으면 내장 팩 음성.
  SpeechSource? packAudio,

  /// 이 항목들만 쓰는 사전(순서대로). 없으면 팩 전체.
  List<String>? only,
  List<int> randoms = const [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
}) {
  final pack = PackDictionaryRepository(BundledPackReader());
  final DictionaryRepository dict = only == null ? pack : SubsetDictionary(pack, only);
  return [
    clockProvider.overrideWithValue(FixedClock(DateTime.utc(2026, 10, 21, 9))),
    idGeneratorProvider.overrideWithValue(SeqIdGenerator()),
    randomSourceProvider.overrideWithValue(ScriptedRandom(randoms)),
    studyRepositoryProvider.overrideWithValue(study ?? InMemoryStudyRepository()),
    settingsRepositoryProvider.overrideWithValue(settings ?? InMemorySettingsRepository()),
    dictionaryProvider.overrideWithValue(dict),
    reviewSchedulerProvider.overrideWithValue(FixedIntervalScheduler()),
    packLocatorProvider.overrideWithValue(pack.locate),
    packTextProvider.overrideWithValue(pack.readText),
    speechSourceProvider.overrideWithValue(packAudio ?? PackAudioSource(dict, pack.locate)),
    audioPlayerProvider.overrideWithValue(player ?? RecordingPlayer()),
    deviceTtsProvider.overrideWithValue(tts ?? RecordingTts()),
    cameraPermissionProvider.overrideWithValue(cameraPermission ?? FakeCameraPermission(CameraPermissionStatus.granted)),
    cameraFeedFactoryProvider.overrideWithValue((cameraFeeds ?? FakeCameraFeeds()).call),
    signTextRecognizerFactoryProvider.overrideWithValue((recognizers ?? FakeRecognizers()).call),
    textTranslatorProvider.overrideWithValue(translator ?? TableTranslator()),
    imageStoreProvider.overrideWithValue(images ?? InMemoryImageStore()),
    onboardingEnabledProvider.overrideWithValue(onboarding),
    if (themeMode != null) themeModeProvider.overrideWithValue(themeMode),
  ];
}

final class RecordingPlayer implements AudioPlayer {
  final played = <SpeechClip>[];

  @override
  Future<void> play(SpeechClip clip) async => played.add(clip);

  @override
  Future<void> stop() async {}
}

final class RecordingTts implements DeviceTts {
  bool korean = true;
  final spoken = <String>[];

  @override
  Future<bool> hasKoreanVoice() async => korean;

  @override
  Future<void> speak(String text, {double rate = 1}) async => spoken.add(text);

  @override
  Future<void> stop() async {}
}

Widget testApp({List<Override>? overrides}) =>
    ProviderScope(overrides: overrides ?? testOverrides(), child: const GanpanApp());

/// 실제 비동기(에셋 읽기·사진 디코드)와 프레임을 번갈아 진행한다. 한 번에 끝나지 않는 일이 여러 단계로 이어지므로
/// (팩 → 회차 → 카드 사진) 몇 차례 반복한다.
Future<void> settleApp(WidgetTester t, {int rounds = 3}) async {
  for (var i = 0; i < rounds; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump(const Duration(milliseconds: 300));
  }
}
