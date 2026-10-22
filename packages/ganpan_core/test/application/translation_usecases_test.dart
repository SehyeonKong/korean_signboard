import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

import '../contracts/text_translator_contract.dart';
import '../fakes/fakes.dart';

void main() {
  textTranslatorContract('TableTranslator', TableTranslator.new);

  group('TranslateLine(FR-MT-04)', () {
    late TableTranslator mt;
    late TranslateLine translate;
    setUp(() {
      mt = TableTranslator(table: {('루나헤어', 'en'): 'Luna Hair'}, models: {'en', 'zh'});
      translate = TranslateLine(mt);
    });

    test('번역하고, 같은 글자 + 같은 언어는 캐시', () async {
      expect(await translate('루나헤어', 'en'), 'Luna Hair');
      expect(await translate('루나 헤어!', 'en'), 'Luna Hair');
      expect(mt.calls, ['루나헤어']);
    });

    test('언어가 다르면 따로 번역', () async {
      await translate('루나헤어', 'en');
      await translate('루나헤어', 'zh');
      expect(mt.calls, hasLength(2));
    });

    test('모델이 없어 null이면 캐시하지 않는다(받은 뒤 다시 번역)', () async {
      mt = TableTranslator(table: {('루나헤어', 'en'): 'Luna Hair'});
      translate = TranslateLine(mt);
      expect(await translate('루나헤어', 'en'), isNull);
      await mt.download('en');
      expect(await translate('루나헤어', 'en'), 'Luna Hair');
    });

    test('예외는 null, 캐시하지 않음', () async {
      mt.throwOnTranslate = true;
      expect(await translate('루나헤어', 'en'), isNull);
      mt.throwOnTranslate = false;
      expect(await translate('루나헤어', 'en'), 'Luna Hair');
    });

    test('한 프레임 새 번역은 10개까지, 캐시 적중은 세지 않음, newFrame으로 되돌림', () async {
      await translate('가게0', 'en');
      translate.newFrame();
      final out = await Future.wait([for (var i = 0; i < 12; i++) translate('가게$i', 'en')]);
      expect(out.where((v) => v != null), hasLength(11), reason: '가게0(캐시) + 새 10개');
      expect(mt.calls, hasLength(11));
      translate.newFrame();
      expect(await translate('가게11', 'en'), isNotNull);
    });

    test('force면 프레임 한도를 넘어도 번역한다(일시정지 프레임)', () async {
      final out = await Future.wait([for (var i = 0; i < 12; i++) translate('가게$i', 'en', force: true)]);
      expect(out.every((v) => v != null), isTrue);
    });

    test('LRU 500', () async {
      for (var i = 0; i < 501; i++) {
        translate.newFrame();
        await translate('가게$i', 'en');
      }
      translate.newFrame();
      await translate('가게0', 'en');
      expect(mt.calls.where((c) => c == '가게0'), hasLength(2));
    });
  });

  group('EnsureTranslationModel(FR-MT-02·03)', () {
    test('이미 있으면 받지 않는다', () async {
      final mt = TableTranslator(models: {'en'});
      expect(await EnsureTranslationModel(mt)('en'), ModelState.ready);
    });

    test('없으면 받는다', () async {
      final mt = TableTranslator();
      expect(await EnsureTranslationModel(mt)('zh'), ModelState.ready);
      expect(await mt.modelState('zh'), ModelState.ready);
    });

    test('실패하면 missing(예외 없음)', () async {
      final mt = TableTranslator()..failDownload = true;
      expect(await EnsureTranslationModel(mt)('en'), ModelState.missing);
    });
  });
}
