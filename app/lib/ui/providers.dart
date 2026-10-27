import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ganpan_core/ganpan_core.dart';

import 'camera/camera_feed.dart';

/// 포트 프로바이더. 기본값은 throw이고 실제 구현은 bootstrap.dart에서 주입한다
/// (테스트에서는 가짜로 덮어쓴다). UI는 어댑터를 직접 import하지 않는다.
Never _inject(String name) => throw UnimplementedError('$name: bootstrap에서 주입');

final clockProvider = Provider<Clock>((ref) => _inject('Clock'));
final idGeneratorProvider = Provider<IdGenerator>((ref) => _inject('IdGenerator'));
final randomSourceProvider = Provider<RandomSource>((ref) => _inject('RandomSource'));
final studyRepositoryProvider = Provider<StudyRepository>((ref) => _inject('StudyRepository'));
final dictionaryProvider = Provider<DictionaryRepository>((ref) => _inject('DictionaryRepository'));
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) => _inject('SettingsRepository'));
final reviewSchedulerProvider = Provider<ReviewScheduler>((ref) => _inject('ReviewScheduler'));

/// 팩 상대 경로(사진·음성) → 화면에서 쓸 위치(asset 키 또는 파일 경로).
final packLocatorProvider = Provider<String Function(String packPath)>((ref) => _inject('packLocator'));

/// 팩 안의 텍스트 파일(정거장 그림 SVG 등). 없으면 null.
final packTextProvider = Provider<Future<String?> Function(String packPath)>((ref) => _inject('packText'));

final speechSourceProvider = Provider<SpeechSource>((ref) => _inject('SpeechSource'));
final audioPlayerProvider = Provider<AudioPlayer>((ref) => _inject('AudioPlayer'));
final deviceTtsProvider = Provider<DeviceTts>((ref) => _inject('DeviceTts'));

final cameraPermissionProvider = Provider<CameraPermission>((ref) => _inject('CameraPermission'));

/// 카메라를 켤 때마다 새 피드를 만든다(설계서 7.4 생명주기).
final cameraFeedFactoryProvider = Provider<CameraFeedFactory>((ref) => _inject('CameraFeedFactory'));

/// 카메라를 켤 때마다 새 인식기를 만든다(끌 때 닫는다). 프레임 형식은 [CameraFeed.frames]와 짝.
final signTextRecognizerFactoryProvider =
    Provider<SignTextRecognizer<Object> Function()>((ref) => _inject('SignTextRecognizer'));

// ---- 유스케이스(포트로 조립) ----

/// 음성은 앱 전체에서 한 인스턴스(요청 토큰을 공유해야 이전 소리가 멈춘다).
/// 간판 글자 → 풀이(사전 → v1.2 LLM).
final meaningResolverProvider = Provider<MeaningResolver>((ref) {
  final local = LocalDictionaryResolver(ref.watch(dictionaryProvider));
  ref.onDispose(local.dispose);
  return ResolverChain([local]);
});

/// 번역 모델(ko + 앱 언어) 내려받는 크기, 실측(D31, PRD FR-MT-02). 카메라 배너와 설정이 같이 쓴다.
const translationModelMb = 50;

final textTranslatorProvider = Provider<TextTranslator>((ref) => _inject('TextTranslator'));

/// https 링크 열기(정책 페이지·사진 원본). 기본은 못 엶(테스트).
final urlOpenerProvider = Provider<Future<bool> Function(String url)>((ref) => (_) async => false);

/// 개인정보처리방침 주소(PACK_BASE_URL 기준). 없으면 설정에 줄을 숨긴다.
final privacyUrlProvider = Provider<String?>((ref) => null);

/// 첫 실행이면 안내(/onboarding)를 띄울지. 위젯 테스트는 기본 false(바로 학습 화면), bootstrap이 true.
final onboardingEnabledProvider = Provider<bool>((ref) => false);

/// 앱 시작 때 콘텐츠 팩 준비·동기화(설계서 6.5). 기본은 아무것도 안 함(테스트), bootstrap이 바꾼다.
final packStartupProvider = Provider<Future<void> Function()>((ref) => () async {});

/// 팩이 바뀔 때마다 버전(사전을 다시 읽어야 하는 화면이 watch).
final packVersionProvider = StreamProvider<int>((ref) => ref.watch(dictionaryProvider).packVersionChanges());

/// 사용자 사진 파일(덱 추가·나중에 보기).
final imageStoreProvider = Provider<ImageStore>((ref) => _inject('ImageStore'));

/// 기계 번역 캐시(LRU 500)를 둔 번역. 앱 전체에서 하나.
final translateLineProvider = Provider((ref) => TranslateLine(ref.watch(textTranslatorProvider)));

final ensureTranslationModelProvider = Provider((ref) => EnsureTranslationModel(ref.watch(textTranslatorProvider)));

/// 시트의 비슷한 간판(색인은 팩이 바뀌면 다시 만든다).
final findSimilarSignsProvider = Provider((ref) {
  final f = FindSimilarSigns(ref.watch(dictionaryProvider), ref.watch(translateLineProvider));
  ref.onDispose(f.dispose);
  return f;
});

/// 카메라 세션 캐시(LRU 200)를 둔 풀이. 앱 전체에서 하나.
final resolveSignTextProvider = Provider((ref) => ResolveSignText(ref.watch(meaningResolverProvider)));

final speakTextProvider = Provider((ref) => SpeakText(
      pack: ref.watch(speechSourceProvider),
      player: ref.watch(audioPlayerProvider),
      tts: ref.watch(deviceTtsProvider),
      settings: ref.watch(settingsRepositoryProvider),
    ));


final startRoundProvider = Provider((ref) => StartRound(
      study: ref.watch(studyRepositoryProvider),
      dictionary: ref.watch(dictionaryProvider),
      settings: ref.watch(settingsRepositoryProvider),
      clock: ref.watch(clockProvider),
      ids: ref.watch(idGeneratorProvider),
    ));

final gradeCardProvider = Provider((ref) => GradeCard(
      study: ref.watch(studyRepositoryProvider),
      scheduler: ref.watch(reviewSchedulerProvider),
      clock: ref.watch(clockProvider),
      ids: ref.watch(idGeneratorProvider),
      random: ref.watch(randomSourceProvider),
    ));

final undoLastGradeProvider = Provider((ref) => UndoLastGrade(
      study: ref.watch(studyRepositoryProvider),
      scheduler: ref.watch(reviewSchedulerProvider),
    ));

final toggleFavoriteProvider = Provider((ref) => ToggleFavorite(
      study: ref.watch(studyRepositoryProvider),
      clock: ref.watch(clockProvider),
    ));

final applyVisitExperienceProvider = Provider((ref) => ApplyVisitExperience(
      study: ref.watch(studyRepositoryProvider),
      dictionary: ref.watch(dictionaryProvider),
      scheduler: ref.watch(reviewSchedulerProvider),
      clock: ref.watch(clockProvider),
    ));

final completeOnboardingProvider = Provider((ref) => CompleteOnboarding(
      study: ref.watch(studyRepositoryProvider),
      applyVisit: ref.watch(applyVisitExperienceProvider),
      clock: ref.watch(clockProvider),
    ));

final finishRoundProvider = Provider((ref) => FinishRound(
      study: ref.watch(studyRepositoryProvider),
      dictionary: ref.watch(dictionaryProvider),
      clock: ref.watch(clockProvider),
    ));

final retryRoundProvider = Provider((ref) => RetryRound(
      study: ref.watch(studyRepositoryProvider),
      clock: ref.watch(clockProvider),
      ids: ref.watch(idGeneratorProvider),
    ));

final nextFlightProvider = Provider((ref) => NextFlight(
      study: ref.watch(studyRepositoryProvider),
      dictionary: ref.watch(dictionaryProvider),
      clock: ref.watch(clockProvider),
    ));

final getRouteMapProvider = Provider((ref) => GetRouteMap(
      study: ref.watch(studyRepositoryProvider),
      dictionary: ref.watch(dictionaryProvider),
    ));

final chooseStopProvider = Provider((ref) => ChooseStop(
      study: ref.watch(studyRepositoryProvider),
      dictionary: ref.watch(dictionaryProvider),
      clock: ref.watch(clockProvider),
    ));

// ---- 덱·퀴즈·미등록 간판(M3) ----

/// 사진 백업 예산(FR-BACKUP-02). 앱 시작과 사진 추가 뒤에 실행.
final exportStatsProvider = Provider((ref) => ExportStats(
      study: ref.watch(studyRepositoryProvider),
      clock: ref.watch(clockProvider),
      appVersion: ref.watch(appVersionProvider),
    ));

/// 앱 버전(bootstrap이 kAppVersion으로).
final appVersionProvider = Provider<String>((ref) => '0.0.0');

final enforceBackupBudgetProvider = Provider((ref) => EnforceBackupBudget(ref.watch(imageStoreProvider)));

/// 복원 뒤 파일 없는 사진 정리(설계서 6.6). 앱 시작 때.
final pruneMissingPhotosProvider = Provider((ref) => PruneMissingPhotos(
      study: ref.watch(studyRepositoryProvider),
      images: ref.watch(imageStoreProvider),
    ));

final backupStatusProvider =
    FutureProvider.autoDispose((ref) => GetBackupStatus(ref.watch(imageStoreProvider))());

final addSignToDeckProvider = Provider((ref) => AddSignToDeck(
      study: ref.watch(studyRepositoryProvider),
      images: ref.watch(imageStoreProvider),
      clock: ref.watch(clockProvider),
    ));

final setInDeckProvider = Provider((ref) => SetInDeck(
      study: ref.watch(studyRepositoryProvider),
      clock: ref.watch(clockProvider),
    ));

final removeCardPhotoProvider = Provider((ref) => RemoveCardPhoto(
      study: ref.watch(studyRepositoryProvider),
      images: ref.watch(imageStoreProvider),
    ));

final buildQuizProvider = Provider((ref) => BuildQuiz(
      dictionary: ref.watch(dictionaryProvider),
      random: ref.watch(randomSourceProvider),
    ));

final answerQuizProvider = Provider((ref) => AnswerQuiz(
      study: ref.watch(studyRepositoryProvider),
      clock: ref.watch(clockProvider),
      ids: ref.watch(idGeneratorProvider),
    ));

final saveUnknownSignProvider = Provider((ref) => SaveUnknownSign(
      study: ref.watch(studyRepositoryProvider),
      images: ref.watch(imageStoreProvider),
      clock: ref.watch(clockProvider),
      ids: ref.watch(idGeneratorProvider),
    ));

final rematchUnknownsProvider = Provider((ref) => RematchUnknowns(
      study: ref.watch(studyRepositoryProvider),
      resolver: ref.watch(meaningResolverProvider),
    ));

final deleteUnknownSignProvider = Provider((ref) => DeleteUnknownSign(
      study: ref.watch(studyRepositoryProvider),
      images: ref.watch(imageStoreProvider),
    ));

/// 카드 행(없으면 null). 덱 추가 버튼 문구("In deck ✓")에 쓴다.
final studyCardProvider = FutureProvider.autoDispose.family<StudyCard?, String>(
  (ref, entryId) => ref.watch(studyRepositoryProvider).card(entryId),
);

final afterPackChangeProvider = Provider((ref) => AfterPackChange(
      study: ref.watch(studyRepositoryProvider),
      dictionary: ref.watch(dictionaryProvider),
      settings: ref.watch(settingsRepositoryProvider),
      clock: ref.watch(clockProvider),
      rematch: ref.watch(rematchUnknownsProvider),
      reconcileTrip: ReconcileTrip(
        study: ref.watch(studyRepositoryProvider),
        dictionary: ref.watch(dictionaryProvider),
        clock: ref.watch(clockProvider),
      ),
    ));

final setVisitExperienceProvider = Provider((ref) => SetVisitExperience(
      study: ref.watch(studyRepositoryProvider),
      applyVisit: ref.watch(applyVisitExperienceProvider),
    ));

/// 첫 실행 안내 완료 시각과 방문 경험.
final profileProvider = FutureProvider.autoDispose((ref) => ref.watch(studyRepositoryProvider).profile());

/// 활성 팩의 카테고리(학습 범위 시트·덱 칩).
final categoriesProvider = FutureProvider((ref) {
  ref.watch(packVersionProvider);
  return ref.watch(dictionaryProvider).categories();
});

// ---- 설정 ----

/// 저장된 설정. 바꾸면 [SettingsController.save]로 저장하고 다시 읽는다.
final settingsProvider = AsyncNotifierProvider<SettingsController, Settings>(SettingsController.new);

class SettingsController extends AsyncNotifier<Settings> {
  @override
  Future<Settings> build() => ref.watch(settingsRepositoryProvider).load();

  Future<void> save(Settings s) async {
    await ref.read(settingsRepositoryProvider).save(s);
    state = AsyncData(s);
  }
}

/// 화면 테마(설계서 7.7): Settings.themeMode → MaterialApp.themeMode.
final themeModeProvider = Provider<ThemeMode>((ref) {
  final mode = ref.watch(settingsProvider).value?.themeMode ?? AppThemeMode.system;
  return switch (mode) {
    AppThemeMode.system => ThemeMode.system,
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
  };
});
