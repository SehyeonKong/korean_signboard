/// BCP-47 태그로 맵에서 값을 고른다(설계서 9장).
/// 순서: 정확한 태그 → 뒤 부분을 하나씩 뗀 태그(zh-Hans-CN → zh-Hans → zh) → en → 아무 값.
/// 밑줄(zh_Hans)은 하이픈으로 본다. 맵이 비면 null.
T? pickByLocale<T>(Map<String, T> byTag, String tag) {
  if (byTag.isEmpty) return null;
  final parts = tag.replaceAll('_', '-').split('-');
  for (var n = parts.length; n > 0; n--) {
    final v = byTag[parts.take(n).join('-')];
    if (v != null) return v;
  }
  return byTag['en'] ?? byTag.values.first;
}
