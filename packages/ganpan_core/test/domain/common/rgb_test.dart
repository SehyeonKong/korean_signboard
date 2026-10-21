import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

void main() {
  test('#RRGGBB를 읽고 다시 쓴다(대문자)', () {
    final c = Rgb.fromHex('#ef7c1c');
    expect((c.r, c.g, c.b), (0xEF, 0x7C, 0x1C));
    expect(c.hex, '#EF7C1C');
  });

  test('형식이 틀리면 FormatException', () {
    for (final bad in ['EF7C1C', '#EF7C1', '#GGGGGG', '']) {
      expect(() => Rgb.fromHex(bad), throwsFormatException, reason: bad);
    }
  });

  test('값이 같으면 같다', () {
    expect(Rgb.fromHex('#00A84D'), const Rgb(0, 0xA8, 0x4D));
  });
}
