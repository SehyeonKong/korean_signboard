import 'dart:collection';

final class AcHit<T> {
  const AcHit(this.start, this.end, this.value);

  /// 찾은 텍스트의 [start, end) (UTF-16 코드 단위).
  final int start;
  final int end;
  final T value;
}

/// 여러 패턴을 한 번에 찾는 Aho-Corasick 오토마톤(설계서 3.2 4단계).
/// 글자 단위는 UTF-16 코드 단위다(한글 음절은 모두 1단위).
final class AhoCorasick<T> {
  AhoCorasick(Map<String, List<T>> patterns) {
    for (final MapEntry(key: p, value: values) in patterns.entries) {
      if (p.isEmpty) continue;
      var s = 0;
      for (final c in p.codeUnits) {
        s = _goto[s][c] ??= _newState();
      }
      _out[s].addAll(values.map((v) => (p.length, v)));
    }
    // 너비 우선으로 실패 링크를 만든다.
    final queue = Queue<int>();
    for (final s in _goto[0].values) {
      _fail[s] = 0;
      queue.add(s);
    }
    while (queue.isNotEmpty) {
      final r = queue.removeFirst();
      for (final MapEntry(key: c, value: s) in _goto[r].entries) {
        queue.add(s);
        var f = _fail[r];
        while (f != 0 && !_goto[f].containsKey(c)) {
          f = _fail[f];
        }
        final next = _goto[f][c];
        _fail[s] = next != null && next != s ? next : 0;
        _out[s].addAll(_out[_fail[s]]);
      }
    }
  }

  final List<Map<int, int>> _goto = [{}];
  final List<int> _fail = [0];
  final List<List<(int length, T value)>> _out = [[]];

  int _newState() {
    _goto.add({});
    _fail.add(0);
    _out.add([]);
    return _goto.length - 1;
  }

  List<AcHit<T>> findAll(String text) {
    final hits = <AcHit<T>>[];
    var s = 0;
    for (var i = 0; i < text.length; i++) {
      final c = text.codeUnitAt(i);
      while (s != 0 && !_goto[s].containsKey(c)) {
        s = _fail[s];
      }
      s = _goto[s][c] ?? 0;
      for (final (len, v) in _out[s]) {
        hits.add(AcHit(i + 1 - len, i + 1, v));
      }
    }
    return hits;
  }
}
