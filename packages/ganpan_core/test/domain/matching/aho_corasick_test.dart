import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

void main() {
  test('겹치는 패턴을 모두 찾는다(위치 포함)', () {
    final ac = AhoCorasick<String>({'분식': ['bunsik'], '분식집': ['bunsikjip'], '식집': ['x']});
    final hits = ac.findAll('행복분식집').map((h) => (h.start, h.end, h.value)).toList();
    expect(hits, containsAll([(2, 4, 'bunsik'), (2, 5, 'bunsikjip'), (3, 5, 'x')]));
    expect(hits, hasLength(3));
  });

  test('같은 패턴이 여러 번 나오면 각각', () {
    final ac = AhoCorasick<int>({'약': [1]});
    expect(ac.findAll('약국약').map((h) => h.start), [0, 2]);
  });

  test('실패 링크로 접미 패턴을 찾는다(he/she/hers)', () {
    final ac = AhoCorasick<String>({'he': ['he'], 'she': ['she'], 'hers': ['hers']});
    expect(ac.findAll('ushers').map((h) => h.value).toSet(), {'she', 'he', 'hers'});
  });

  test('빈 패턴은 무시', () {
    final ac = AhoCorasick<int>({'': [1], '가': [2]});
    expect(ac.findAll('가').map((h) => h.value), [2]);
  });
}
