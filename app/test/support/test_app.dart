import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:ganpan/adapters/content/pack_dictionary_repository.dart';
import 'package:ganpan/adapters/content/pack_reader.dart';
import 'package:ganpan/adapters/voice/voice_adapters.dart';
import 'package:ganpan/ui/app.dart';
import 'package:ganpan/ui/providers.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../../packages/ganpan_core/test/fakes/fakes.dart';

/// 위젯 테스트용 조립: 인메모리 저장소 + 실제 내장 팩 + 고정 시계·난수.
List<Override> testOverrides({
  InMemoryStudyRepository? study,
  InMemorySettingsRepository? settings,
  ThemeMode? themeMode,
  RecordingPlayer? player,
  RecordingTts? tts,
  List<int> randoms = const [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
}) {
  final dict = PackDictionaryRepository(BundledPackReader());
  return [
    clockProvider.overrideWithValue(FixedClock(DateTime.utc(2026, 10, 21, 9))),
    idGeneratorProvider.overrideWithValue(SeqIdGenerator()),
    randomSourceProvider.overrideWithValue(ScriptedRandom(randoms)),
    studyRepositoryProvider.overrideWithValue(study ?? InMemoryStudyRepository()),
    settingsRepositoryProvider.overrideWithValue(settings ?? InMemorySettingsRepository()),
    dictionaryProvider.overrideWithValue(dict),
    reviewSchedulerProvider.overrideWithValue(FixedIntervalScheduler()),
    packLocatorProvider.overrideWithValue(dict.locate),
    packTextProvider.overrideWithValue(dict.readText),
    speechSourceProvider.overrideWithValue(PackAudioSource(dict, dict.locate)),
    audioPlayerProvider.overrideWithValue(player ?? RecordingPlayer()),
    deviceTtsProvider.overrideWithValue(tts ?? RecordingTts()),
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
