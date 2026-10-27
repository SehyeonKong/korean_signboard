import '../study/study_scope.dart';

/// 화면 테마(설계서 7.7). 기본은 기기 설정에 맞춤.
enum AppThemeMode { system, light, dark }

/// 앱 설정(PRD FR-SET-01). 항목은 필요한 일차에 늘린다.
final class Settings {
  const Settings({
    this.studyScope = const ScopeAll(),
    this.themeMode = AppThemeMode.system,
    this.autoPlay = false,
    this.deviceVoiceNoticeShown = false,
    this.dataSaver = false,
    this.uiLanguage,
    this.stableMs = 400,
  });

  final StudyScope studyScope;
  final AppThemeMode themeMode;

  /// 뒷면이 보이면 키워드 발음을 자동 재생(FR-SET-01).
  final bool autoPlay;

  /// "device voice" 표시를 이미 보여줬는지(FR-VOICE-07).
  final bool deviceVoiceNoticeShown;

  /// 데이터 절약: 모바일 데이터에선 팩 사진·음성을 안 받는다(FR-CONTENT-05, FR-SET-01).
  final bool dataSaver;

  /// 앱 언어 BCP-47(`en`, `zh-Hans`). null = 기기 설정(FR-SET-01, FR-ONBOARD-01).
  final String? uiLanguage;

  /// 카메라 안정 시간(FR-CAM-04: 200·400·800ms).
  final int stableMs;

  static const stableChoices = [200, 400, 800];

  Settings copyWith({
    StudyScope? studyScope,
    AppThemeMode? themeMode,
    bool? autoPlay,
    bool? deviceVoiceNoticeShown,
    bool? dataSaver,
    String? Function()? uiLanguage,
    int? stableMs,
  }) =>
      Settings(
        studyScope: studyScope ?? this.studyScope,
        themeMode: themeMode ?? this.themeMode,
        autoPlay: autoPlay ?? this.autoPlay,
        deviceVoiceNoticeShown: deviceVoiceNoticeShown ?? this.deviceVoiceNoticeShown,
        dataSaver: dataSaver ?? this.dataSaver,
        uiLanguage: uiLanguage == null ? this.uiLanguage : uiLanguage(),
        stableMs: stableMs ?? this.stableMs,
      );

  @override
  bool operator ==(Object other) =>
      other is Settings &&
      other.studyScope == studyScope &&
      other.themeMode == themeMode &&
      other.autoPlay == autoPlay &&
      other.deviceVoiceNoticeShown == deviceVoiceNoticeShown &&
      other.dataSaver == dataSaver &&
      other.uiLanguage == uiLanguage &&
      other.stableMs == stableMs;

  @override
  int get hashCode => Object.hash(studyScope, themeMode, autoPlay, deviceVoiceNoticeShown, dataSaver, uiLanguage, stableMs);
}
