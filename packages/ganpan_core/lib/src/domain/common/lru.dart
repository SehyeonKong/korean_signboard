/// 크기 제한 캐시. 꺼내거나 넣으면 가장 최근이 되고, 넘치면 가장 오래 안 쓴 것부터 버린다.
final class Lru<K, V> {
  Lru(this.capacity) {
    if (capacity < 1) throw ArgumentError.value(capacity, 'capacity', '1 이상');
  }

  final int capacity;
  final _map = <K, V>{}; // 넣은 순서를 지킨다(LinkedHashMap)

  int get length => _map.length;

  bool containsKey(K key) => _map.containsKey(key);

  V? operator [](K key) {
    if (!_map.containsKey(key)) return null;
    final v = _map.remove(key) as V;
    _map[key] = v;
    return v;
  }

  void operator []=(K key, V value) {
    _map.remove(key);
    _map[key] = value;
    if (_map.length > capacity) _map.remove(_map.keys.first);
  }

  void remove(K key) => _map.remove(key);

  void clear() => _map.clear();
}
