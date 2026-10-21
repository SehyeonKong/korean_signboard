/// 되돌리기 스택. 최대 [limit]개, 넘으면 가장 오래된 것을 버린다.
final class UndoStack<T> {
  UndoStack({this.limit = 20});

  final int limit;
  final List<T> _items = [];

  int get length => _items.length;
  bool get canUndo => _items.isNotEmpty;
  T? get peek => _items.isEmpty ? null : _items.last;

  void push(T item) {
    _items.add(item);
    if (_items.length > limit) _items.removeAt(0);
  }

  T pop() {
    if (_items.isEmpty) throw StateError('되돌릴 것이 없다');
    return _items.removeLast();
  }

  void clear() => _items.clear();
}
