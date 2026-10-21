import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'tokens.dart';
import 'typography.dart';

/// 그림자(--shadow, --shadow-sm).
const paperShadow = [BoxShadow(color: Color(0x8C14213D), offset: Offset(0, 14), blurRadius: 30, spreadRadius: -16)];
const paperShadowSm = [BoxShadow(color: Color(0x7314213D), offset: Offset(0, 6), blurRadius: 16, spreadRadius: -10)];

/// 에어메일 줄무늬(−45°: accent 10 · paper 8 · air 10 · paper 8).
class AirmailPainter extends CustomPainter {
  const AirmailPainter({required this.accent, required this.paper, required this.air});

  final Color accent;
  final Color paper;
  final Color air;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = paper);
    const period = 36.0;
    final bands = [(0.0, 10.0, accent), (18.0, 28.0, air)];
    final p = Paint();
    // 45° 회전한 좌표에서 띠를 그린다
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-math.pi / 4);
    final r = size.longestSide;
    for (var x = -r * 1.5; x < r * 1.5; x += period) {
      for (final (a, b, c) in bands) {
        p.color = c;
        canvas.drawRect(Rect.fromLTRB(x + a, -r, x + b, r), p);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(AirmailPainter old) => old.accent != accent || old.paper != paper || old.air != air;
}

/// 점선 테두리 둥근 사각형(.kbox, 섹션 구분선 등).
class DashedRRectPainter extends CustomPainter {
  const DashedRRectPainter({
    required this.color,
    this.strokeWidth = 3,
    this.radius = 10,
    this.dash = 6,
    this.gap = 4,
    this.halo,
  });

  final Color color;
  final double strokeWidth;
  final double radius;
  final double dash;
  final double gap;

  /// 바깥 흰 테(가독성).
  final Color? halo;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    if (halo != null) {
      canvas.drawRRect(
          rrect.inflate(strokeWidth / 2 + 1),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = halo!);
    }
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = color;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += dash + gap) {
        canvas.drawPath(m.extractPath(d, math.min(d + dash, m.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(DashedRRectPainter old) => old.color != color || old.halo != halo;
}

/// 가로 점선.
class DashedLine extends StatelessWidget {
  const DashedLine({super.key, required this.color, this.thickness = 1.5, this.dash = 5, this.gap = 4});

  final Color color;
  final double thickness;
  final double dash;
  final double gap;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: thickness,
        width: double.infinity,
        child: CustomPaint(painter: _DashPainter(color, thickness, dash, gap)),
      );
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color, this.t, this.dash, this.gap);

  final Color color;
  final double t;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = t;
    for (var x = 0.0; x < size.width; x += dash + gap) {
      canvas.drawLine(Offset(x, t / 2), Offset(math.min(x + dash, size.width), t / 2), p);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

/// 원형 도장(ringSVG): 바깥 글자 고리 + 가운데 작은 글자와 큰 글자.
class RingStamp extends StatelessWidget {
  const RingStamp({
    super.key,
    required this.center,
    this.sub = 'No.',
    this.text = 'FOUND IN KOREA · GANPAN ·',
    this.size = 96,
    this.color,
  });

  final String center;
  final String sub;
  final String text;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: -14 * math.pi / 180,
        child: CustomPaint(
          size: Size.square(size),
          painter: _RingPainter(center, sub, text, color ?? context.tokens.accent),
        ),
      );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.center, this.sub, this.text, this.color);

  final String center;
  final String sub;
  final String text;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 132; // viewBox 132
    canvas.save();
    canvas.scale(s);
    final c = const Offset(66, 66);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..color = color;
    canvas.drawCircle(c, 62, stroke..strokeWidth = 3);
    canvas.drawCircle(c, 56, stroke..strokeWidth = 1.2);
    canvas.drawCircle(c, 36, stroke..strokeWidth = 1.2);

    // 고리 글자: 반지름 48, 9 시 방향에서 시작해 시계 방향
    final style = TextStyle(
        fontFamily: GFonts.mono, fontSize: 9.5, fontWeight: FontWeight.w700, color: color, letterSpacing: 0);
    const radius = 48.0;
    var angle = math.pi; // 왼쪽
    for (final ch in text.characters) {
      final tp = TextPainter(text: TextSpan(text: ch, style: style), textDirection: TextDirection.ltr)..layout();
      final adv = tp.width + 2.2;
      final a = angle + (adv / 2) / radius;
      canvas.save();
      canvas.translate(c.dx + radius * math.cos(a), c.dy + radius * math.sin(a));
      canvas.rotate(a + math.pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height));
      canvas.restore();
      angle += adv / radius;
    }
    _centered(canvas, sub, Offset(66, 62),
        TextStyle(fontFamily: GFonts.mono, fontSize: 10, fontWeight: FontWeight.w700, color: color));
    _centered(canvas, center, Offset(66, 84),
        TextStyle(fontFamily: GFonts.body, fontSize: center.length > 3 ? 13 : 22, fontWeight: FontWeight.w700, color: color));
    canvas.restore();
  }

  /// y는 글자 바닥선.
  void _centered(Canvas canvas, String s, Offset at, TextStyle style) {
    final tp = TextPainter(text: TextSpan(text: s, style: style), textDirection: TextDirection.ltr)..layout();
    tp.paint(canvas, Offset(at.dx - tp.width / 2, at.dy - tp.computeDistanceToActualBaseline(ui.TextBaseline.alphabetic)));
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.center != center || old.color != color || old.text != text;
}

/// 배경(그라운드): 세로 그라데이션 + 여권 무늬 고리(아래 중앙 바깥에서 퍼지는 원).
class GroundBackground extends StatelessWidget {
  const GroundBackground({super.key, required this.child, this.skyline = false});

  final Widget child;

  /// 아래쪽 도시 실루엣.
  final bool skyline;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: t.ground,
          stops: t.groundStops,
        ),
      ),
      child: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _GuillochePainter(t.groundLines))),
        if (skyline)
          Positioned(
            left: -14,
            right: -14,
            bottom: 0,
            height: 150,
            child: Opacity(
              opacity: t.skyOpacity,
              child: CustomPaint(painter: _SkylinePainter(t.skyInk)),
            ),
          ),
        Positioned.fill(child: child),
      ]),
    );
  }
}

class _GuillochePainter extends CustomPainter {
  const _GuillochePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 1.15);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color;
    final maxR = (c - Offset.zero).distance;
    for (var r = 13.5; r < maxR; r += 14) {
      canvas.drawCircle(c, r, p);
    }
  }

  @override
  bool shouldRepaint(_GuillochePainter old) => old.color != color;
}

/// 프로토타입 SKYLINE 경로(viewBox 390×150, 늘려 그림).
class _SkylinePainter extends CustomPainter {
  const _SkylinePainter(this.color);

  final Color color;

  static const _pts = <(double, double)>[
    (0, 150), (0, 118), (22, 118), (22, 96), (38, 96), (38, 118), (52, 118), (52, 82), (78, 82), (78, 118),
    (90, 118), (90, 70), (104, 60), (118, 70), (118, 118), (128, 118), (128, 100), (148, 100), (148, 118),
    (160, 118), (160, 40), (164, 40), (164, 12), (168, 12), (168, 40), (172, 40), (172, 118), (182, 118),
    (182, 88), (212, 88), (212, 118), (220, 118), (220, 64), (242, 64), (242, 118), (254, 118), (254, 94),
    (272, 94), (272, 118), (286, 118), (286, 78), (306, 64), (326, 78), (326, 118), (338, 118), (338, 104),
    (390, 104), (390, 150),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 390, sy = size.height / 150;
    final path = Path()..moveTo(_pts.first.$1 * sx, _pts.first.$2 * sy);
    for (final (x, y) in _pts.skip(1)) {
      path.lineTo(x * sx, y * sy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SkylinePainter old) => old.color != color;
}
