import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

void main() {
  group('Jamo.decompose', () {
    test('종성 있는 글자는 3개', () {
      expect(Jamo.decompose('각').runes.toList(), [0x1100, 0x1161, 0x11A8]);
    });

    test('종성 없는 글자는 초성·중성 2개', () {
      expect(Jamo.decompose('가').runes.toList(), [0x1100, 0x1161]);
    });

    test('쌍자음 초성(ㄲ)·겹받침(ㄺ)', () {
      expect(Jamo.decompose('깕').runes.toList(), [0x1101, 0x1161, 0x11B0]);
    });

    test('마지막 글자 힣', () {
      expect(Jamo.decompose('힣').runes.toList(), [0x1112, 0x1175, 0x11C2]);
    });

    test('한글이 아닌 글자는 그대로 통과', () {
      expect(Jamo.decompose('A가1'), 'A가1');
    });

    test('여러 글자는 이어 붙인다(세탁소 = 7자모)', () {
      expect(Jamo.decompose('세탁소').runes, hasLength(7));
    });
  });

  group('Jamo.withinOne (밴드 1 편집거리 ≤ 1)', () {
    bool w(String a, String b) => Jamo.withinOne(Jamo.decompose(a), Jamo.decompose(b));

    test('같으면 0 → true', () => expect(w('세탁소', '세탁소'), isTrue));

    test('자모 1개 바꿈(새탁소: ㅔ→ㅐ) → true', () => expect(w('새탁소', '세탁소'), isTrue));

    test('자모 1개 빠짐(세타소: ㄱ 받침 없음) → true', () => expect(w('세타소', '세탁소'), isTrue));

    test('자모 1개 더함(세탁손) → true', () => expect(w('세탁손', '세탁소'), isTrue));

    test('자모 2개 다름(새타소) → false', () => expect(w('새타소', '세탁소'), isFalse));

    test('길이 차이 2 이상이면 바로 false', () => expect(Jamo.withinOne('abc', 'a'), isFalse));

    test('빈 문자열 경계', () {
      expect(Jamo.withinOne('', ''), isTrue);
      expect(Jamo.withinOne('', 'a'), isTrue);
      expect(Jamo.withinOne('', 'ab'), isFalse);
    });
  });

  group('Jamo.ocrCost (D42: 글꼴이 비슷한 자모는 반만 센다, 반 단위 정수)', () {
    int c(String a, String b, {int max = 9}) => Jamo.ocrCost(Jamo.decompose(a), Jamo.decompose(b), max: max);

    test('같으면 0', () => expect(c('세탁소', '세탁소'), 0));

    test('비슷한 짝 치환은 1: 받침 ㄲ/ㄱ(약굮), 모음 ㅐ/ㅔ(새탁소)', () {
      expect(c('약굮', '약국'), 1);
      expect(c('새탁소', '세탁소'), 1);
    });

    test('비슷하지 않은 치환·삽입·삭제는 2', () {
      expect(c('붐식', '분식'), 2, reason: '받침 ㅁ/ㄴ');
      expect(c('세타소', '세탁소'), 2, reason: 'ㄱ 받침 빠짐');
    });

    test('삼접살 → 삼겹살 = ㄱ→ㅈ(2) + ㅕ→ㅓ(1) = 3', () => expect(c('삼접살', '삼겹살'), 3));

    test('초성과 받침은 같은 글자라도 짝이 아니다(자리가 다르면 2)', () {
      expect(c('가', '각'), 2);
    });

    test('max를 넘으면 max + 1에서 멈춘다', () => expect(c('가나다', '라마바', max: 3), 4));
  });
}
