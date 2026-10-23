import 'package:flutter/foundation.dart';

/// 카메라 계측 로그(설계서 6.1, NFR-PERF 측정용). 디버그 빌드, 또는 프로파일·릴리스 빌드에
/// `--dart-define=GANPAN_PERF=true`를 주면 켜진다. 출시 빌드에는 넣지 않는다.
const kPerfLog = kDebugMode || bool.fromEnvironment('GANPAN_PERF');

void perfLog(String message) {
  if (kPerfLog) debugPrint(message);
}
