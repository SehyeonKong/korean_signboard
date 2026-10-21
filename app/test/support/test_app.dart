import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:ganpan/adapters/content/pack_dictionary_repository.dart';
import 'package:ganpan/adapters/content/pack_reader.dart';
import 'package:ganpan/ui/app.dart';
import 'package:ganpan/ui/providers.dart';

import '../../../packages/ganpan_core/test/fakes/fakes.dart';

/// 위젯 테스트용 조립: 인메모리 저장소 + 실제 내장 팩 + 고정 시계·난수.
List<Override> testOverrides({
  InMemoryStudyRepository? study,
  InMemorySettingsRepository? settings,
  ThemeMode? themeMode,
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
    if (themeMode != null) themeModeProvider.overrideWithValue(themeMode),
  ];
}

Widget testApp({List<Override>? overrides}) =>
    ProviderScope(overrides: overrides ?? testOverrides(), child: const GanpanApp());
