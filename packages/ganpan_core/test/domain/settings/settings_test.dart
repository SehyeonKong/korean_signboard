import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

void main() {
  test('발음 자동 재생은 기본 꺼짐 (FR-SWIPE-15)', () => expect(const Settings().autoPlay, isFalse));
}
