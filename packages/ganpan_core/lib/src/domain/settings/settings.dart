import '../study/study_scope.dart';

/// 화면 테마(설계서 7.7). 기본은 기기 설정에 맞춤.
enum AppThemeMode { system, light, dark }

/// 앱 설정(PRD FR-SET-01). 항목은 필요한 일차에 늘린다.
final class Settings {
  const Settings({this.studyScope = const ScopeAll(), this.themeMode = AppThemeMode.system});

  final StudyScope studyScope;
  final AppThemeMode themeMode;

  Settings copyWith({StudyScope? studyScope, AppThemeMode? themeMode}) =>
      Settings(studyScope: studyScope ?? this.studyScope, themeMode: themeMode ?? this.themeMode);

  @override
  bool operator ==(Object other) =>
      other is Settings && other.studyScope == studyScope && other.themeMode == themeMode;

  @override
  int get hashCode => Object.hash(studyScope, themeMode);
}
