import 'package:flutter/widgets.dart';

/// 앱이 지원하는 UI 로케일(설계서 9장). 로케일을 추가하면 ARB 파일과 이 목록만 바꾼다.
abstract final class SupportedLocales {
  static const all = <Locale>[
    Locale('en'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
  ];
}
