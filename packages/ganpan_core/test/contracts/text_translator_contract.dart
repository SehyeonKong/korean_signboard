import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

/// TextTranslator 계약(설계서 6.9). 모델이 없는 상태로 만든 번역기를 넘긴다.
void textTranslatorContract(String name, TextTranslator Function() create) {
  group('TextTranslator 계약: $name', () {
    late TextTranslator t;
    setUp(() => t = create());

    test('모델이 없으면 missing, translate는 null', () async {
      expect(await t.modelState('en'), ModelState.missing);
      expect(await t.translate('약국', 'en'), isNull);
    });

    test('download 뒤 ready, 번역문은 비지 않는다', () async {
      expect(await t.download('en'), ModelState.ready);
      expect(await t.modelState('en'), ModelState.ready);
      expect(await t.translate('약국', 'en'), isNotEmpty);
    });

    test('빈 문자열은 빈 문자열', () async {
      await t.download('en');
      expect(await t.translate('', 'en'), '');
    });

    test('deleteModel 뒤 다시 missing', () async {
      await t.download('en');
      await t.deleteModel('en');
      expect(await t.modelState('en'), ModelState.missing);
    });
  });
}
