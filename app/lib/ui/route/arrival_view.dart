import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../l10n/app_localizations.dart';
import '../common/ganpan_icons.dart';
import '../common/paper.dart';
import '../common/stars.dart';
import '../common/tokens.dart';
import '../common/typography.dart';
import '../learn/widgets/round_ticket.dart';
import 'stop_view.dart';

/// 도착 화면(PRD FR-ROUTE-04): 엽서(정거장 그림·번호·도시·이름·태그·소개·처음 맞힌 수·별) + 원형 도장,
/// 다음 정거장 미리보기 또는 Trip complete, Retry / Next flight.
class ArrivalView extends ConsumerWidget {
  const ArrivalView({
    super.key,
    required this.roundNo,
    required this.result,
    required this.onRetry,
    required this.onNext,
  });

  final int roundNo;
  final FinishResult result;
  final VoidCallback onRetry;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final tag = Localizations.localeOf(context).toLanguageTag();
    final stop = result.stop == null ? null : ref.watch(stopViewProvider(result.stop!.id)).value;
    final next = result.nextStop == null ? null : ref.watch(stopViewProvider(result.nextStop!.id)).value;
    String two(int n) => n.toString().padLeft(2, '0');
    final st = stop?.stop;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        RoundTicket(
          roundNo: roundNo,
          total: result.total,
          done: result.total - 1,
          arrived: true,
          destination: l.arrivedTag,
          destinationKo: st?.name['ko'],
          illustration: stop?.svg,
        ),
        const SizedBox(height: 14),
        Expanded(
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              // 엽서
              Stack(clipBehavior: Clip.none, children: [
                DecoratedBox(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), boxShadow: paperShadow),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: CustomPaint(
                      painter: AirmailPainter(accent: t.accent, paper: t.paper, air: t.air),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Container(
                          decoration: BoxDecoration(color: t.paper, borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            _Scene(svg: stop?.svg),
                            const SizedBox(height: 10),
                            Text(
                              '${l.stopNo(two(stop?.no ?? 0)).toUpperCase()}'
                              '${st == null ? '' : ' · ${(st.city.isEmpty ? '' : st.city[tag.startsWith('zh') ? 'zh-Hans' : 'en'] ?? '').toUpperCase()}'}',
                              style: GFonts.label(t.accent),
                            ),
                            const SizedBox(height: 10),
                            Text(st?.nameFor(tag) ?? '', style: TextStyle(fontSize: 26, height: 1.15, fontWeight: FontWeight.w700, color: t.ink)),
                            const SizedBox(height: 2),
                            Text.rich(TextSpan(children: [
                              TextSpan(text: st?.name['ko'] ?? '', style: const TextStyle(locale: GFonts.ko)),
                              if (st != null && st.tag.isNotEmpty) TextSpan(text: ' · ${pickByLocale(st.tag, tag)}'),
                            ]), style: TextStyle(fontSize: 14, color: t.inkSoft)),
                            const SizedBox(height: 10),
                            if (st != null && st.blurb.isNotEmpty)
                              Text(pickByLocale(st.blurb, tag)!,
                                  style: tag.startsWith('zh')
                                      ? TextStyle(fontSize: 15, height: 1.4, color: t.air)
                                      : TextStyle(fontFamily: GFonts.hand, fontSize: 21, height: 1.1, color: t.air)),
                            const SizedBox(height: 10),
                            DashedLine(color: t.line),
                            const SizedBox(height: 10),
                            Row(children: [
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(l.firstTry.toUpperCase(), style: GFonts.label(t.inkSoft)),
                                  const SizedBox(height: 2),
                                  Text('${result.firstGood} / ${result.total}',
                                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: t.ink)),
                                ]),
                              ),
                              Stars(result.stars, size: 26),
                            ]),
                          ]),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 16,
                  top: 128,
                  child: RingStamp(
                    center: two(stop?.no ?? 0),
                    sub: l.stopShort,
                    text: 'ARRIVED · ${(st?.nameFor('en') ?? '').toUpperCase()} ·',
                    size: 104,
                  ),
                ),
              ]),
              const SizedBox(height: 14),
              // 다음 정거장 또는 완주
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(color: t.paper, borderRadius: BorderRadius.circular(14), boxShadow: paperShadowSm),
                child: Row(children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: next == null ? t.navy : t.paperAlt,
                    ),
                    child: Center(
                      child: next == null
                          ? starIcon(t.gold, 30)
                          : (next.svg == null
                              ? GIcon(GIcons.flag, size: 24, color: t.ink)
                              : SvgPicture.string(next.svg!, width: 36, height: 36, theme: SvgTheme(currentColor: t.ink))),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: next != null
                        ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(l.nextStop(two(next.no)).toUpperCase(),
                                style: GFonts.label(t.inkSoft, size: 9)),
                            Text(next.stop.nameFor(tag), style: TextStyle(fontWeight: FontWeight.w700, color: t.ink)),
                            Text(next.stop.name['ko'] ?? '', style: GFonts.korean(size: 12, weight: FontWeight.w400, color: t.inkSoft)),
                          ])
                        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text((result.justCompleted ? l.tripComplete : l.freeTravel).toUpperCase(),
                                style: GFonts.label(t.inkSoft, size: 9)),
                            Text(result.justCompleted ? l.tripDoneD(result.stopCount, result.starSum) : l.chooseNext,
                                style: TextStyle(fontWeight: FontWeight.w700, color: t.ink)),
                            Text(l.freeHint, style: TextStyle(fontSize: 12, color: t.inkSoft)),
                          ]),
                  ),
                ]),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: OutlinedButton(
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(
                backgroundColor: t.againBg,
                foregroundColor: t.gInk,
                side: BorderSide(color: t.gInk, width: 2),
                shape: const StadiumBorder(),
                minimumSize: const Size.fromHeight(54),
              ),
              child: Text(result.stars < 3 ? l.retry3 : l.flyAgain, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton(
              onPressed: onNext,
              style: FilledButton.styleFrom(
                backgroundColor: t.cta,
                foregroundColor: t.ctaInk,
                shape: const StadiumBorder(),
                minimumSize: const Size.fromHeight(54),
              ),
              child: Text(result.nextStop != null ? l.nextFlight : l.chooseStop,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
          ),
        ]),
      ]),
    );
  }
}

class _Scene extends StatelessWidget {
  const _Scene({required this.svg});

  final String? svg;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 176,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: dark ? [t.paperAlt, t.paper] : const [Color(0xFFDCE8F6), Color(0xFFF4F8FC)],
          ),
        ),
        child: Stack(children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 26,
            child: ColoredBox(color: dark ? t.paperAlt : const Color(0xFFE3EBF4)),
          ),
          Center(
            child: svg == null
                ? GIcon(GIcons.flag, size: 80, color: t.ink)
                : SvgPicture.string(svg!, width: 150, height: 150, theme: SvgTheme(currentColor: t.ink)),
          ),
        ]),
      ),
    );
  }
}
