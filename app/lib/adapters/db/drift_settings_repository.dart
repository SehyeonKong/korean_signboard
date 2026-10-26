import 'package:ganpan_core/ganpan_core.dart';

import 'database.dart';

/// 설정을 키-값 테이블에 저장한다. 모르는 값은 기본값으로 읽는다.
final class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  final GanpanDatabase _db;

  static const _scope = 'study_scope';
  static const _theme = 'theme_mode';
  // v1.0.1부터 기본 꺼짐(FR-SWIPE-15). 예전 키는 기본값 true가 저장돼 있어 새 키로 바꾼다.
  static const _autoPlay = 'auto_play_on_flip';
  static const _voiceNotice = 'device_voice_notice_shown';
  static const _dataSaver = 'data_saver';
  static const _uiLanguage = 'ui_language';
  static const _stableMs = 'stable_ms';

  @override
  Future<Settings> load() async {
    final kv = {for (final r in await _db.select(_db.settingsTable).get()) r.key: r.value};
    return Settings(
      studyScope: StudyScope.decode(kv[_scope]),
      themeMode: AppThemeMode.values.asNameMap()[kv[_theme]] ?? AppThemeMode.system,
      autoPlay: kv[_autoPlay] == 'true',
      deviceVoiceNoticeShown: kv[_voiceNotice] == 'true',
      dataSaver: kv[_dataSaver] == 'true',
      uiLanguage: switch (kv[_uiLanguage]) { null || '' => null, final v => v },
      stableMs: switch (int.tryParse(kv[_stableMs] ?? '')) {
        final v? when Settings.stableChoices.contains(v) => v,
        _ => 400,
      },
    );
  }

  @override
  Future<void> save(Settings s) => _db.transaction(() async {
        for (final (k, v) in [
          (_scope, s.studyScope.code),
          (_theme, s.themeMode.name),
          (_autoPlay, '${s.autoPlay}'),
          (_voiceNotice, '${s.deviceVoiceNoticeShown}'),
          (_dataSaver, '${s.dataSaver}'),
          (_uiLanguage, s.uiLanguage ?? ''),
          (_stableMs, '${s.stableMs}'),
        ]) {
          await _db.into(_db.settingsTable).insertOnConflictUpdate(SettingsTableCompanion.insert(key: k, value: v));
        }
      });
}
