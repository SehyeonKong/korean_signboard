/// 순수 Dart 색 값(core는 dart:ui의 Color를 쓰지 않는다).
final class Rgb {
  const Rgb(this.r, this.g, this.b);

  /// `#RRGGBB`만 받는다.
  factory Rgb.fromHex(String hex) {
    final m = _hex.firstMatch(hex);
    if (m == null) throw FormatException('색은 #RRGGBB여야 한다', hex);
    final v = int.parse(m[1]!, radix: 16);
    return Rgb((v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF);
  }

  static final _hex = RegExp(r'^#([0-9A-Fa-f]{6})$');

  final int r;
  final int g;
  final int b;

  String get hex => '#${[r, g, b].map((c) => c.toRadixString(16).padLeft(2, '0')).join().toUpperCase()}';

  @override
  bool operator ==(Object other) => other is Rgb && other.r == r && other.g == g && other.b == b;

  @override
  int get hashCode => Object.hash(r, g, b);

  @override
  String toString() => 'Rgb($hex)';
}
