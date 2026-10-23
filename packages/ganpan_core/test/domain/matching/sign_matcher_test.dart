import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

import '../../builders/builders.dart';

SignEntry _e(String id, String kw, {List<String> aliases = const [], MatchType type = MatchType.category}) =>
    SignEntryBuilder().id(id).keyword(kw).aliases(aliases).matchType(type).build();

final _entries = [
  _e('bunsik', '분식', aliases: ['분식집']),
  _e('setakso', '세탁소'),
  _e('yakguk', '약국'),
  _e('pyeonuijeom', '편의점'),
  _e('gimbap', '김밥'),
  _e('cafe', '카페'),
  _e('bookcafe', '북카페'),
  _e('naganeungot', '나가는 곳'),
  _e('annae', '안내', type: MatchType.exact),
  _e('gs25', 'GS25', aliases: ['지에스25'], type: MatchType.brand),
  _e('cu', 'CU', aliases: ['씨유'], type: MatchType.brand),
  _e('gimbapcheonguk', '김밥천국', type: MatchType.brand),
  _e('olive_young', '올리브영', aliases: ['OLIVE YOUNG'], type: MatchType.brand),
];

final _m = SignMatcher.build(_entries);

String? _id(String raw) => _m.match(raw)?.entry.id;

void main() {
  group('D08 브랜드 선행 대조', () {
    test('GS25 편의점 → 브랜드가 업종 키워드보다 우선(AC-16)', () {
      final r = _m.match('GS25 편의점')!;
      expect(r.entry.id, 'gs25');
      expect(r.kind, MatchKind.brand);
      expect(r.matchedText, 'GS25');
    });

    test('대소문자·공백 무시(gs 25)', () => expect(_id('gs 25'), 'gs25'));

    test('라틴 별칭(OLIVE YOUNG)도 브랜드로', () => expect(_id('Olive Young 명동점'), 'olive_young'));

    test('한글 브랜드 키워드는 부분 포함으로도 우선(김밥천국 > 김밥)', () {
      expect(_id('김밥천국 강남점'), 'gimbapcheonguk');
    });

    test('2글자 이하 라틴 브랜드는 낱말 전체가 같을 때만(CUP → CU 아님)', () {
      expect(_id('CUP COFFEE'), isNull);
      expect(_id('CU 편의점'), 'cu');
    });

    test('브랜드의 한글 별칭(씨유)', () => expect(_id('씨유'), 'cu'));
  });

  group('D08 정확 일치·별칭', () {
    test('키워드와 정확히 같으면 exact', () {
      final r = _m.match('세탁소')!;
      expect((r.entry.id, r.kind), ('setakso', MatchKind.exact));
    });

    test('별칭과 정확히 같으면 exact', () {
      final r = _m.match('분식집')!;
      expect((r.entry.id, r.kind, r.matchedText), ('bunsik', MatchKind.exact, '분식집'));
    });

    test('공백·기호가 섞여도 정규화 후 같으면 exact("나가는곳", "나가는 곳!")', () {
      expect(_m.match('나가는곳')!.kind, MatchKind.exact);
      expect(_id('나가는 곳!'), 'naganeungot');
    });

    test('exact 유형은 정확 일치로만 매칭', () {
      expect(_m.match('안내')!.entry.id, 'annae');
      expect(_id('관광안내'), isNull);
    });
  });

  group('D09 부분 포함(Aho-Corasick) 최장·뒤쪽 우선', () {
    test('행복분식 → bunsik (AC-15)', () {
      final r = _m.match('행복분식')!;
      expect((r.entry.id, r.kind, r.matchedText), ('bunsik', MatchKind.partial, '분식'));
    });

    test('"행복 분식!" → bunsik, 원문 위치를 가리킨다(AC-15)', () {
      final r = _m.match('행복 분식!')!;
      expect(r.entry.id, 'bunsik');
      expect(r.span, (3, 5));
      expect(r.matchedText, '분식');
    });

    test('OO약국 → yakguk (AC-16)', () => expect(_id('OO약국'), 'yakguk'));

    test('최장 일치: 동네북카페 → bookcafe (카페보다 김)', () => expect(_id('동네북카페'), 'bookcafe'));

    test('같은 항목의 긴 별칭을 고른다: 행복분식집 → matchedText 분식집', () {
      expect(_m.match('행복분식집')!.matchedText, '분식집');
    });

    test('길이가 같으면 뒤쪽 우선: 분식카페 → cafe', () => expect(_id('분식카페'), 'cafe'));

    test('matchType 우선: 김밥천국김밥 → 브랜드(뒤쪽·길이보다 우선)', () {
      expect(_id('김밥천국김밥'), 'gimbapcheonguk');
    });

    test('한글이 없고 브랜드도 아니면 null', () => expect(_id('OPEN 24H'), isNull));

    test('빈 문자열 → null', () => expect(_id(''), isNull));
  });

  group('D10 자모 퍼지(3음절 이상)와 exact 유형 제한', () {
    test('새탁소(3음절 OCR 오타) → setakso, fuzzy (AC-15)', () {
      final r = _m.match('새탁소')!;
      expect((r.entry.id, r.kind), ('setakso', MatchKind.fuzzy));
    });

    test('붐식(2음절 오타) → 퍼지 매칭 안 함 (AC-15)', () => expect(_id('붐식'), isNull));

    test('상호 뒤의 오타도 창으로 찾는다: 행복새탁소 → setakso, 원문 위치', () {
      final r = _m.match('행복 새탁소')!;
      expect((r.entry.id, r.span, r.matchedText), ('setakso', (3, 6), '새탁소'));
    });

    test('자모 2개 이상 다르면 매칭 안 함(새타소)', () => expect(_id('새타소'), isNull));

    test('퍼지보다 부분 포함이 먼저: 편의점새탁소 → pyeonuijeom', () {
      expect(_m.match('편의점새탁소')!.kind, MatchKind.partial);
    });

    test('exact 유형은 퍼지도 안 함', () {
      final m = SignMatcher.build([_e('ipguk', '입국심사', type: MatchType.exact)]);
      expect(m.match('입국심사'), isNotNull);
      expect(m.match('입국심서'), isNull);
    });

    test('나가는곳 오타(나가는곧) → naganeungot', () => expect(_id('나가는곧'), 'naganeungot'));

    test('부분 포함 키워드보다 긴 키워드가 퍼지로 맞으면 퍼지(D39: 산겹살식당 → 삼겹살, 식당 아님)', () {
      final m = SignMatcher.build([_e('samgyeopsal', '삼겹살'), _e('sikdang', '식당')]);
      final r = m.match('산겹살식당')!;
      expect((r.entry.id, r.kind, r.matchedText), ('samgyeopsal', MatchKind.fuzzy, '산겹살'));
      expect(m.match('삼겹살식당')!.entry.id, 'samgyeopsal', reason: '바른 글자는 부분 포함(최장)');
      expect(m.match('할매식당')!.entry.id, 'sikdang');
    });
  });

  test('라틴·숫자가 섞인 단어는 한글 조각으로 색인하지 않는다(D40: PC방의 "방"이 다방·세탁방에 걸림)', () {
    final m = SignMatcher.build([
      _e('pisibang', 'PC방', aliases: ['피시방'], type: MatchType.brand),
      _e('gs25', 'GS25', aliases: ['지에스25'], type: MatchType.brand),
      _e('dabang', '다방'),
    ]);
    expect(m.match('빽다방')!.entry.id, 'dabang');
    expect(m.match('세탁방'), isNull);
    expect(m.match('레전드 PC방')!.entry.id, 'pisibang');
    expect(m.match('피시방')!.entry.id, 'pisibang');
    expect(m.match('지에스25 편의점')!.entry.id, 'gs25');
  });

  test('항목이 없으면 항상 null', () => expect(SignMatcher.build(const []).match('분식'), isNull));
}
