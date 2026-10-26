import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

void main() {
  test('용량을 넘으면 가장 오래 안 쓴 것부터 버린다', () {
    final c = Lru<String, int>(2);
    c['a'] = 1;
    c['b'] = 2;
    expect(c['a'], 1); // a를 최근으로
    c['c'] = 3;
    expect(c.containsKey('b'), isFalse);
    expect(c.containsKey('a'), isTrue);
    expect(c.length, 2);
  });

  test('null 값도 저장한다(없음도 캐시)', () {
    final c = Lru<String, int?>(2);
    c['x'] = null;
    expect(c.containsKey('x'), isTrue);
    expect(c['x'], isNull);
  });

  test('remove와 clear', () {
    final c = Lru<String, int>(3)
      ..['a'] = 1
      ..['b'] = 2;
    c.remove('a');
    expect(c.containsKey('a'), isFalse);
    c.clear();
    expect(c.length, 0);
  });

  test('용량은 1 이상', () => expect(() => Lru<String, int>(0), throwsArgumentError));
}
