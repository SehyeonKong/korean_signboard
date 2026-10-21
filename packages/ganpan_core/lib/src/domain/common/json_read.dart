/// JSON 읽기 도우미. 형식이 틀리면 필드 경로를 담은 FormatException을 던진다.
/// 패키지 내부 전용(공개 API에 내보내지 않음).
extension type const JsonRead(Map<String, Object?> json) {
  T req<T>(String key) {
    final v = json[key];
    if (v is T && v != null) return v;
    throw FormatException(v == null ? "필수 필드 '$key'가 없다" : "'$key'의 형식이 틀렸다(${T.toString()} 필요)", json);
  }

  T? opt<T>(String key) {
    final v = json[key];
    if (v == null) return null;
    if (v is T) return v as T;
    throw FormatException("'$key'의 형식이 틀렸다(${T.toString()} 필요)", json);
  }

  List<String> strings(String key, {bool required = true}) {
    final v = json[key];
    if (v == null && !required) return const [];
    if (v is List && v.every((e) => e is String)) return List.unmodifiable(v.cast<String>());
    throw FormatException("'$key'는 문자열 목록이어야 한다", json);
  }

  Map<String, Object?> obj(String key) {
    final v = json[key];
    if (v is Map) return v.cast<String, Object?>();
    throw FormatException("'$key'는 객체여야 한다", json);
  }

  Map<String, Object?>? optObj(String key) {
    final v = json[key];
    if (v == null) return null;
    if (v is Map) return v.cast<String, Object?>();
    throw FormatException("'$key'는 객체여야 한다", json);
  }

  E enumOf<E extends Enum>(String key, List<E> values, {E? orElse}) {
    final v = json[key];
    if (v == null && orElse != null) return orElse;
    for (final e in values) {
      if (e.name == v) return e;
    }
    throw FormatException("'$key'는 ${values.map((e) => e.name).join('·')} 중 하나여야 한다 (지금: $v)", json);
  }

  /// 로케일 → 문자열 맵.
  Map<String, String> localized(String key) {
    final m = obj(key);
    if (m.values.every((v) => v is String)) return Map.unmodifiable(m.cast<String, String>());
    throw FormatException("'$key'는 로케일 → 문자열 맵이어야 한다", json);
  }
}
