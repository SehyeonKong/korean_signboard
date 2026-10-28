import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/l10n/app_localizations.dart';
import 'package:ganpan/ui/providers.dart' show translationModelMb;

/// QA M9: 카메라 배너와 설정에 적힌 번역 모델 크기가 같다.
void main() {
  for (final locale in const [Locale('en'), Locale('zh'), Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans')]) {
    test('${locale.toLanguageTag()}: 카메라 배너 = 설정', () {
      final l = lookupAppLocalizations(locale);
      int? mb(String s) => int.tryParse(RegExp(r'(\d+)\s*MB').firstMatch(s)?.group(1) ?? '');
      expect(mb(l.modelReady(translationModelMb)), mb(l.camDlTitle(translationModelMb)));
      expect(mb(l.camDlTitle(translationModelMb)), translationModelMb);
    });
  }
}
