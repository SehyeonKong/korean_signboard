import 'dart:io';

import 'package:flutter/services.dart';
import 'package:ganpan/ui/common/typography.dart';

/// 앱 글꼴을 실제로 읽는다(골든·레이아웃 넘침 검사용). 기본 테스트 글꼴은 글자마다 정사각형이라 실제보다 넓다.
Future<void> loadTestFonts() async {
  for (final (family, files) in [
    ('GanpanSansKR', ['GanpanSansKR-Regular.ttf', 'GanpanSansKR-Bold.ttf']),
    ('IBMPlexMono', ['IBMPlexMono-Medium.ttf', 'IBMPlexMono-Bold.ttf']),
    ('NanumPen', ['NanumPenScript-Latin.ttf']),
  ]) {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$f').readAsBytesSync())));
    }
    await loader.load();
  }
  // 테스트 환경에는 시스템 대체 글꼴이 없어 간체자가 네모로 나온다 → macOS의 유니코드 글꼴을 대체로(테스트 전용)
  const cjk = '/System/Library/Fonts/Supplemental/Arial Unicode.ttf';
  if (File(cjk).existsSync()) {
    await (FontLoader('TestCJK')..addFont(Future.value(ByteData.sublistView(File(cjk).readAsBytesSync())))).load();
    GFonts.labelFallback = const [GFonts.body, 'TestCJK'];
  }
}
