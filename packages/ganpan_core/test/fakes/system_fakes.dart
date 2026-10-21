import 'package:ganpan_core/ganpan_core.dart';

final class FixedClock implements Clock {
  FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;
}

final class MutableClock implements Clock {
  MutableClock(this._now);

  DateTime _now;

  @override
  DateTime now() => _now;

  void advance(Duration d) => _now = _now.add(d);

  void set(DateTime t) => _now = t;
}

/// `id-1`, `id-2` … 순서로 만든다.
final class SeqIdGenerator implements IdGenerator {
  SeqIdGenerator({this.prefix = 'id'});

  final String prefix;
  int _n = 0;

  @override
  String newId() => '$prefix-${++_n}';
}

/// 재삽입 위치, 퀴즈 보기 순서처럼 난수 결과를 고정한다.
final class ScriptedRandom implements RandomSource {
  ScriptedRandom(List<int> script) : _script = List.of(script);

  final List<int> _script;
  int _i = 0;

  @override
  int nextInt(int max) {
    if (_i >= _script.length) {
      throw StateError('ScriptedRandom: 준비한 값 ${_script.length}개를 다 썼다');
    }
    final v = _script[_i++];
    if (v < 0 || v >= max) {
      throw StateError('ScriptedRandom: $v 는 0..${max - 1} 범위 밖');
    }
    return v;
  }
}
