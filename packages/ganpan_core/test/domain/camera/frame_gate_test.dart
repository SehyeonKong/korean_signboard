import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

Duration ms(int v) => Duration(milliseconds: v);

void main() {
  test('처리 중에는 새 프레임을 버린다(FR-CAM-02)', () {
    final g = FrameGate();
    expect(g.tryEnter(ms(0)), isTrue);
    expect(g.tryEnter(ms(500)), isFalse);
    g.exit();
    expect(g.tryEnter(ms(500)), isTrue);
  });

  test('처리를 시작한 간격이 최소 150ms', () {
    final g = FrameGate();
    expect(g.tryEnter(ms(0)), isTrue);
    g.exit();
    expect(g.tryEnter(ms(100)), isFalse);
    expect(g.tryEnter(ms(149)), isFalse);
    expect(g.tryEnter(ms(150)), isTrue);
  });

  test('간격은 바꿀 수 있다', () {
    final g = FrameGate(minInterval: ms(50));
    expect(g.tryEnter(ms(0)), isTrue);
    g.exit();
    expect(g.tryEnter(ms(50)), isTrue);
  });

  test('reset하면 처리 중 표시와 간격 기록을 지운다', () {
    final g = FrameGate();
    g.tryEnter(ms(1000));
    g.reset();
    expect(g.busy, isFalse);
    expect(g.tryEnter(ms(0)), isTrue);
  });
}
