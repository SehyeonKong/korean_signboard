import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:ganpan_core/ganpan_core.dart';
import 'package:path_provider/path_provider.dart';

import 'adapters/camera/camera_adapters.dart';
import 'adapters/content/content_boot.dart';
import 'adapters/content/file_pack_store.dart';
import 'adapters/content/http_pack_source.dart';
import 'adapters/content/pack_dictionary_repository.dart';
import 'adapters/content/pack_reader.dart';
import 'adapters/db/database.dart';
import 'adapters/db/drift_settings_repository.dart';
import 'adapters/db/drift_study_repository.dart';
import 'adapters/images/file_image_store.dart';
import 'adapters/ocr/mlkit_sign_text_recognizer.dart';
import 'adapters/srs/fsrs_review_scheduler.dart';
import 'adapters/system/network_status.dart';
import 'adapters/system/system_adapters.dart';
import 'adapters/system/url_opener.dart';
import 'adapters/translate/mlkit_text_translator.dart';
import 'adapters/voice/voice_adapters.dart';
import 'app_version.dart';
import 'ui/providers.dart';

/// 조립 지점(설계서 1장 의존성 주입). 포트의 실제 구현은 여기서만 만든다.
List<Override> bootstrap() {
  _registerFontLicenses();
  final db = GanpanDatabase.open();
  final bundled = BundledPackReader();
  final dictionary = PackDictionaryRepository(bundled);
  final settings = DriftSettingsRepository(db);
  final packs = FilePackStore(
    () async => Directory('${(await getApplicationDocumentsDirectory()).path}/packs'),
    AssetBundledPackFiles(),
  );
  const base = HttpContentPackSource.configuredBaseUrl;
  return [
    clockProvider.overrideWithValue(const SystemClock()),
    idGeneratorProvider.overrideWithValue(UuidGenerator()),
    randomSourceProvider.overrideWithValue(DartRandomSource()),
    studyRepositoryProvider.overrideWithValue(DriftStudyRepository(db)),
    settingsRepositoryProvider.overrideWithValue(settings),
    dictionaryProvider.overrideWithValue(dictionary),
    reviewSchedulerProvider.overrideWithValue(FsrsReviewScheduler()),
    packLocatorProvider.overrideWithValue(dictionary.locate),
    packTextProvider.overrideWithValue(dictionary.readText),
    speechSourceProvider.overrideWithValue(PackAudioSource(dictionary, dictionary.locate)),
    audioPlayerProvider.overrideWithValue(JustAudioPlayer()),
    deviceTtsProvider.overrideWithValue(FlutterDeviceTts()),
    cameraPermissionProvider.overrideWithValue(const PluginCameraPermission()),
    cameraFeedFactoryProvider.overrideWithValue(PluginCameraFeed.new),
    signTextRecognizerFactoryProvider.overrideWithValue(MlKitSignTextRecognizer.new),
    textTranslatorProvider.overrideWithValue(MlKitTextTranslator()),
    onboardingEnabledProvider.overrideWithValue(true),
    appVersionProvider.overrideWithValue(kAppVersion),
    urlOpenerProvider.overrideWithValue(openUrlWithPlatform),
    privacyUrlProvider.overrideWithValue(base.isEmpty ? null : '${base.replaceAll(RegExp(r'/+$'), '')}/privacy/'),
    packStartupProvider.overrideWith((ref) => ContentPackBoot(
          dictionary: dictionary,
          store: packs,
          bundled: bundled,
          after: ref.read(afterPackChangeProvider),
          sync: base.isEmpty
              ? null
              : SyncContentPack(
                  source: HttpContentPackSource(base),
                  store: packs,
                  network: const ChannelNetworkStatus(),
                  settings: settings,
                  clock: const SystemClock(),
                  appVersion: kAppVersion,
                ),
        ).run),
    imageStoreProvider.overrideWithValue(FileImageStore(
      () async => Directory('${(await getApplicationDocumentsDirectory()).path}/user_images'),
      UuidGenerator(),
    )),
  ];
}

void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (pkg, file) in [
      (['Ganpan Sans KR (IBM Plex Sans KR 부분집합)', 'IBM Plex Mono'], 'OFL-IBMPlex.txt'),
      (['Nanum Pen Script'], 'OFL-NanumPenScript.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks(pkg, await rootBundle.loadString('assets/fonts/$file'));
    }
  });
}
