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
}
