import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'tokens.dart';

const _starSvg =
    '<svg viewBox="0 0 24 24"><path fill="currentColor" d="M12 2.8l2.8 5.8 6.3.9-4.6 4.4 1.1 6.3L12 17.2l-5.6 3 1.1-6.3L2.9 9.5l6.3-.9z"/></svg>';

/// 별 3칸(켜진 칸은 금색).
class Stars extends StatelessWidget {
  const Stars(this.count, {super.key, this.size = 13});

  final int count;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      label: '$count / 3',
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (var k = 0; k < 3; k++)
          Padding(
            padding: const EdgeInsets.only(right: 1),
            child: SvgPicture.string(_starSvg,
                width: size, height: size, theme: SvgTheme(currentColor: k < count ? t.gold : t.line)),
          ),
      ]),
    );
  }
}

/// 별 하나(완주 띠, 자유 여행 원).
Widget starIcon(Color color, double size) =>
    SvgPicture.string(_starSvg, width: size, height: size, theme: SvgTheme(currentColor: color));
