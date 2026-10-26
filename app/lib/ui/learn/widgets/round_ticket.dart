import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../l10n/app_localizations.dart';
import '../../common/ganpan_icons.dart';
import '../../common/paper.dart';
import '../../common/tokens.dart';
import '../../common/typography.dart';

/// 회차 티켓(탑승권): 회차 번호, 10칸 진행선과 비행기, 목적지, 학습 범위 버튼. PRD FR-ROUTE-02.
class RoundTicket extends StatelessWidget {
  const RoundTicket({
    super.key,
    required this.roundNo,
    required this.total,
    required this.done,
    required this.destination,
    required this.destinationKo,
    this.illustration,
    this.onRoute,
    this.onScope,
    this.arrived = false,
  });

  final int roundNo;
  final int total;
  final int done;
  final String? destination;
  final String? destinationKo;

  /// 정거장 선화 SVG 문자열(없으면 깃발).
  final String? illustration;
  final VoidCallback? onRoute;
  final VoidCallback? onScope;

  /// 도착 화면: 진행선이 끝까지 차고 비행기 대신 목적지 테두리가 강조된다.
  final bool arrived;

  /// 티켓은 높이가 고정이라 글자를 1.3배까지만(NFR-A11Y-01).
  @override
  Widget build(BuildContext context) =>
      MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: Builder(builder: _build));

  Widget _build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final n = total < 2 ? 2 : total;
    final at = arrived ? n - 1 : done.clamp(0, n - 1);
    return Semantics(
      container: true,
      label: '${l.round} $roundNo, ${done + 1} / $total',
      child: SizedBox(
        height: 62,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.paper,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: paperShadowSm,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 66,
                      decoration: BoxDecoration(
                        color: t.accent,
                        borderRadius: const BorderRadius.horizontal(
                          left: Radius.circular(14),
                        ),
                      ),
                      child: FittedBox(fit: BoxFit.scaleDown, child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            l.round.toUpperCase(),
                            style: GFonts.label(Colors.white, size: 8),
                          ),
                          Text(
                            roundNo.toString().padLeft(2, '0'),
                            style: const TextStyle(
                              fontSize: 26,
                              height: 1,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      )),
                    ),
                    Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: _VDash(color: t.line),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 14, right: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 28,
                                child: LayoutBuilder(
                                  builder: (context, c) {
                                    final w = c.maxWidth - 18;
                                    double xOf(int k) => 9 + w * k / (n - 1);
                                    return Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Positioned(
                                          left: 9,
                                          right: 9,
                                          top: 13,
                                          child: DashedLine(
                                            color: t.line,
                                            thickness: 2,
                                          ),
                                        ),
                                        AnimatedPositioned(
                                          duration: const Duration(
                                            milliseconds: 500,
                                          ),
                                          curve: const Cubic(.3, .7, .3, 1),
                                          left: 9,
                                          top: 13,
                                          width: w * at / (n - 1),
                                          child: Container(
                                            height: 2,
                                            color: t.accent,
                                          ),
                                        ),
                                        for (var k = 0; k < n - 1; k++)
                                          if (k != at || arrived)
                                            Positioned(
                                              left: xOf(k) - 4,
                                              top: 10,
                                              child: Container(
                                                width: 8,
                                                height: 8,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: k < at
                                                      ? t.accent
                                                      : t.paper,
                                                  border: Border.all(
                                                    color: k < at
                                                        ? t.accent
                                                        : (t.paper ==
                                                                  Colors.white
                                                              ? const Color(
                                                                  0xFFB7C3D6,
                                                                )
                                                              : t.line),
                                                    width: 2,
                                                  ),
                                                ),
                                              ),
                                            ),
                                        if (!arrived)
                                          AnimatedPositioned(
                                            duration: const Duration(
                                              milliseconds: 500,
                                            ),
                                            curve: const Cubic(.3, .7, .3, 1),
                                            left: xOf(at) - 11,
                                            top: 2,
                                            child: RotatedBox(
                                              quarterTurns: 1,
                                              child: GIcon(
                                                GIcons.plane,
                                                size: 22,
                                                color: t.ink,
                                              ),
                                            ),
                                          ),
                                        Positioned(
                                          right: -6,
                                          top: -4,
                                          child: GestureDetector(
                                            onTap: onRoute,
                                            child: Semantics(
                                              button: true,
                                              label:
                                                  '${l.routeMap}: ${destination ?? ''}',
                                              child: Container(
                                                width: 30,
                                                height: 30,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: t.paper == Colors.white
                                                      ? Colors.white
                                                      : t.paperAlt,
                                                  border: Border.all(
                                                    color: arrived
                                                        ? t.accent
                                                        : t.line,
                                                    width: 2,
                                                  ),
                                                ),
                                                child: Center(
                                                  child: illustration == null
                                                      ? GIcon(
                                                          GIcons.flag,
                                                          size: 16,
                                                          color: t.ink,
                                                        )
                                                      : SvgPicture.string(
                                                          illustration!,
                                                          width: 22,
                                                          height: 22,
                                                          theme: SvgTheme(
                                                            currentColor: t.ink,
                                                          ),
                                                        ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (destination != null)
                                          Positioned(
                                            left: 9,
                                            bottom: -14,
                                            child: ExcludeSemantics(
                                              child: Text.rich(
                                                TextSpan(
                                                  children: [
                                                    TextSpan(
                                                      text: arrived
                                                          ? destination!
                                                          : l.toDest(
                                                              destination!,
                                                            ),
                                                    ),
                                                    if (destinationKo !=
                                                        null) ...[
                                                      const TextSpan(
                                                        text: ' · ',
                                                      ),
                                                      TextSpan(
                                                        text: destinationKo,
                                                        style: const TextStyle(
                                                          locale: GFonts.ko,
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                                style: GFonts.label(
                                                  t.inkSoft,
                                                  size: 8.5,
                                                ).copyWith(letterSpacing: 1),
                                                maxLines: 1,
                                              ),
                                            ),
                                          ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ),
                            if (!arrived) const SizedBox(width: 12),
                            if (!arrived)
                              Semantics(
                                button: true,
                                label: l.filter,
                                child: GestureDetector(
                                  onTap: onScope,
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: t.paperAlt,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: GIcon(
                                        GIcons.settings,
                                        size: 18,
                                        color: t.ink,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // 티켓 펀치 구멍
            for (final top in [-8.0, 54.0])
              Positioned(
                left: 58,
                top: top,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.ground.first,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _VDash extends StatelessWidget {
  const _VDash({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => ClipRect(
      child: Column(
        children: [
          for (var y = 0.0; y + 5 <= c.maxHeight; y += 9) ...[
            Container(width: 2, height: 5, color: color),
            const SizedBox(height: 4),
          ],
        ],
      ),
    ),
  );
}
