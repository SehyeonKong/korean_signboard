import 'dart:math' as math;
import 'dart:ui' as ui;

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
import 'stop_view.dart';

/// 노선도(PRD FR-ROUTE-06·08·12): 지그재그 경로, 지역 띠, 정거장 원, 위쪽 집계, 아래 Fly to 버튼.
/// [flyFrom]이 있으면 그 정거장에서 현재 정거장까지 경로를 따라 비행기가 날아간다.
class RouteMapView extends ConsumerStatefulWidget {
  const RouteMapView({
    super.key,
    required this.map,
    required this.flyFrom,
    required this.hasNextRound,
    required this.onFly,
    required this.onPick,
    required this.onLanded,
    required this.onScope,
    this.emptyScope,
    this.onStudyAll,
  });

  final RouteMap map;
  final String? flyFrom;
  final bool hasNextRound;
  final VoidCallback onFly;

  /// 자유 여행에서 정거장을 눌렀을 때.
  final void Function(String stopId) onPick;
  final VoidCallback onLanded;
  final VoidCallback onScope;

  /// 고른 학습 범위가 비어 회차를 못 만들 때 그 범위 이름(QA H2). 버튼이 "전체 카드로"가 된다.
  final String? emptyScope;
  final VoidCallback? onStudyAll;

  @override
  ConsumerState<RouteMapView> createState() => _RouteMapViewState();
}

/// 프로토타입 renderRoute의 좌표(폭 358 기준).
final class _Layout {
  _Layout(RouteMap m, double width) {
    final s = width / 358;
    final stops = m.stops.ordered;
    final cur = m.trip.currentStopId;
    var y = 4.0;
    for (final (i, st) in stops.indexed) {
      if (i == 0 || st.regionId != stops[i - 1].regionId) {
        if (i > 0) y += 14;
        heads.add((y, st.regionId));
        y += 34;
      }
      final x = (i.isOdd ? 164 : 18) * s;
      final now = st.id == cur;
      pos.add(Offset(now ? x - 10 : x, y));
      points.add(Offset(x + 88 * s, y + 35 + (now ? 11 : 0)));
      y += now ? 186 : 132;
    }
    height = y + 40;
    stationWidth = 176 * s;
  }

  final pos = <Offset>[];
  final points = <Offset>[];
  final heads = <(double, String)>[];
  late final double height;
  late final double stationWidth;

  /// 점들을 잇는 부드러운 곡선(세로 ±70 제어점).
  static Path curve(List<Offset> pts) {
    final p = Path();
    if (pts.isEmpty) return p;
    p.moveTo(pts.first.dx, pts.first.dy);
    for (var k = 1; k < pts.length; k++) {
      final a = pts[k - 1], b = pts[k];
      final d = b.dy >= a.dy ? 70.0 : -70.0;
      p.cubicTo(a.dx, a.dy + d, b.dx, b.dy - d, b.dx, b.dy);
    }
    return p;
  }
}

class _RouteMapViewState extends ConsumerState<RouteMapView> with SingleTickerProviderStateMixin {
  final _scroll = ScrollController();
  late final AnimationController _fly = AnimationController(vsync: this);
  bool _flying = false;
  Path? _leg;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void didUpdateWidget(RouteMapView old) {
    super.didUpdateWidget(old);
    if (widget.flyFrom != null && widget.flyFrom != old.flyFrom) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _start());
    }
  }

  @override
  void dispose() {
    _fly.dispose();
    _scroll.dispose();
    super.dispose();
  }

  _Layout _layout(double width) => _Layout(widget.map, width);

  /// 조금만 내려가면 제목이 반쯤 잘려 보이니, 제목 높이보다 덜 내려갈 때는 맨 위에 둔다(QA L6).
  double _offset(double y) => (y < 160 ? 0.0 : y).clamp(0, _scroll.position.maxScrollExtent);

  Future<void> _start() async {
    if (!mounted || !_scroll.hasClients) return;
    final width = context.size?.width ?? 358;
    final lay = _layout(width - 32);
    final ids = widget.map.stops.ids;
    final cur = ids.indexOf(widget.map.trip.currentStopId);
    final from = widget.flyFrom == null ? -1 : ids.indexOf(widget.flyFrom!);
    final reduce = MediaQuery.of(context).disableAnimations;
    if (cur < 0) return;
    if (from < 0 || from == cur || reduce) {
      _scroll.jumpTo(_offset(lay.pos[cur].dy - 150));
      if (widget.flyFrom != null) widget.onLanded();
      return;
    }
    final legPts = from < cur ? lay.points.sublist(from, cur + 1) : lay.points.sublist(cur, from + 1).reversed.toList();
    final hops = (cur - from).abs();
    final free = widget.map.trip.isComplete;
    final ms = !free && hops == 1 ? 1700 : (900 + 120 * hops).clamp(900, 3000);
    setState(() {
      _leg = _Layout.curve(legPts);
      _flying = true;
    });
    _scroll.jumpTo(_offset(lay.points[from].dy - 200));
    await Future<void>.delayed(const Duration(milliseconds: 350)); // 깬 정거장에서 잠깐 쉬었다가 이륙
    if (!mounted) return;
    _fly.duration = Duration(milliseconds: ms);
    _fly.addListener(_follow);
    await _fly.forward(from: 0);
    _fly.removeListener(_follow);
    if (!mounted) return;
    setState(() => _flying = false);
    widget.onLanded();
  }

  void _follow() {
    final m = _leg?.computeMetrics().firstOrNull;
    if (m == null || !_scroll.hasClients) return;
    final tan = m.getTangentForOffset(m.length * Curves.easeInOutQuad.transform(_fly.value));
    if (tan != null) _scroll.jumpTo((tan.position.dy - 220).clamp(0, _scroll.position.maxScrollExtent));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final tag = Localizations.localeOf(context).toLanguageTag();
    final m = widget.map;
    final trip = m.trip;
    final free = trip.isComplete;
    final newCount = m.stops.ordered.where((s) => trip.isNew(s.id)).length;
    final current = m.stops.byId(trip.currentStopId);
    final open = m.openRound;
    final scopeEmpty = open == null && !widget.hasNextRound && widget.emptyScope != null;
    final canFly = (open != null || widget.hasNextRound || scopeEmpty) && !_flying;
    final ctaSub = open != null
        ? '${l.round.toUpperCase()} ${open.no.toString().padLeft(2, '0')}'
        : widget.hasNextRound
            ? l.roundSigns((trip.roundNo + 1).toString().padLeft(2, '0'), RoundPlanner.roundSize)
            : null;
    final ctaLabel = scopeEmpty
        ? l.scopeEmptyCta(widget.emptyScope!)
        : current == null
        ? l.allCaught
        : open != null
            ? l.continueTo(current.nameFor(tag))
            : widget.hasNextRound
                ? l.flyTo(current.nameFor(tag))
                : l.allCaught;

    return LayoutBuilder(builder: (context, c) {
      final lay = _layout(c.maxWidth - 32);
      final ids = m.stops.ids;
      final cur = ids.indexOf(trip.currentStopId);
      final from = widget.flyFrom == null ? -1 : ids.indexOf(widget.flyFrom!);
      // 지난 정거장을 다시 할 때도 이미 지나온 길은 그대로 그린다.
      final lastCleared = ids.lastIndexWhere((id) => trip.stateOf(id) == StopState.cleared);
      final flownUpTo = free
          ? lay.points.length - 1
          : math.max(lastCleared, _flying && from >= 0 && from < cur ? from : cur);
      return Stack(children: [
        Positioned.fill(
          child: SingleChildScrollView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.tripKick(m.total).toUpperCase(), style: GFonts.label(t.gMuted)),
                    const SizedBox(height: 2),
                    Text(l.myRoute, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: t.gInk)),
                  ]),
                ),
                Material(
                  color: t.paper,
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: widget.onScope,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      child: Row(children: [
                        GIcon(GIcons.settings, size: 16, color: t.ink),
                        const SizedBox(width: 6),
                        Text(l.filter.toUpperCase(), style: GFonts.label(t.ink)),
                      ]),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 10),
              if (free)
                _Banner(color: t.navy == Colors.white ? const Color(0xFF14213D) : t.navy, children: [
                  starIcon(t.gold, 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(TextSpan(children: [
                      TextSpan(text: l.tripComplete, style: TextStyle(color: t.gold, fontWeight: FontWeight.w700)),
                      TextSpan(text: ' · ${l.freeHint}'),
                    ]), style: const TextStyle(color: Colors.white, fontSize: 13)),
                  ),
                ]),
              if (newCount > 0)
                _Banner(color: t.accent, children: [
                  Text(l.newStops(newCount), style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                ]),
              Container(
                height: 40,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(color: t.paper, borderRadius: BorderRadius.circular(20), boxShadow: paperShadowSm),
                child: Row(children: [
                  Text(l.cleared.toUpperCase(), style: GFonts.label(t.inkSoft)),
                  const SizedBox(width: 10),
                  Text('${m.cleared} / ${m.total}', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: t.ink)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: m.total == 0 ? 0 : m.cleared / m.total,
                        minHeight: 6,
                        color: t.accent,
                        backgroundColor: t.paperAlt,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('★ ${m.starSum}', style: GFonts.label(t.inkSoft)),
                ]),
              ),
              SizedBox(
                height: lay.height,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _fly,
                      builder: (context, _) => CustomPaint(
                        painter: _PathPainter(
                          all: lay.points,
                          flownUpTo: flownUpTo,
                          free: free,
                          leg: _flying ? _leg : null,
                          legProgress: Curves.easeInOutQuad.transform(_fly.value),
                          todo: t.gLine,
                          accent: t.accent,
                          legColor: free ? (t.navy == Colors.white ? t.gInk : t.navy) : t.accent,
                        ),
                      ),
                    ),
                  ),
                  for (final (y, region) in lay.heads)
                    Positioned(
                      left: 0,
                      right: 0,
                      top: y,
                      height: 24,
                      child: _RegionBand(
                        name: m.stops.regions.where((r) => r.id == region).firstOrNull?.nameFor(tag) ?? region,
                      ),
                    ),
                  for (final (i, st) in m.stops.ordered.indexed)
                    Positioned(
                      left: lay.pos[i].dx,
                      top: lay.pos[i].dy,
                      width: lay.stationWidth + (st.id == trip.currentStopId ? 20 : 0),
                      child: _Station(
                        stopId: st.id,
                        no: i + 1,
                        state: trip.stateOf(st.id, catalog: m.stops),
                        stars: trip.records[st.id]?.bestStars ?? 0,
                        isNew: trip.isNew(st.id),
                        landing: _flying && i == cur,
                        onTap: trip.canChoose(st.id, m.stops) && st.id != trip.currentStopId && !_flying
                            ? () => widget.onPick(st.id)
                            : null,
                      ),
                    ),
                  if (_flying && _leg != null)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: AnimatedBuilder(
                          animation: _fly,
                          builder: (context, _) => Stack(clipBehavior: Clip.none, children: [
                            _Flyer(leg: _leg!, progress: Curves.easeInOutQuad.transform(_fly.value)),
                          ]),
                        ),
                      ),
                    ),
                ]),
              ),
            ]),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 120,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [t.ground.last.withValues(alpha: 0), t.ground.last],
                  stops: const [0, .75],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 12,
          height: 58,
          child: Opacity(
            opacity: canFly ? 1 : .6,
            child: Material(
              color: t.cta,
              shape: const StadiumBorder(),
              elevation: 4,
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: canFly ? (scopeEmpty ? widget.onStudyAll : widget.onFly) : null,
                child: Padding(
                  padding: const EdgeInsets.only(left: 22, right: 8),
                  child: Row(children: [
                    Expanded(
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        if (ctaSub != null) Text(ctaSub.toUpperCase(), style: GFonts.label(t.gold, size: 9)),
                        Text(ctaLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: t.ctaInk, fontWeight: FontWeight.w700, fontSize: 16)),
                      ]),
                    ),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: t.accent, shape: BoxShape.circle),
                      child: Center(child: RotatedBox(quarterTurns: 1, child: GIcon(GIcons.plane, size: 20, color: Colors.white))),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ]);
    });
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.color, required this.children});

  final Color color;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
        child: Row(children: children),
      );
}

class _RegionBand extends StatelessWidget {
  const _RegionBand({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(children: [
      Expanded(child: DashedLine(color: t.gLine)),
      const SizedBox(width: 10),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(color: t.lockedBg, borderRadius: BorderRadius.circular(12)),
        child: Text(name.toUpperCase(), style: GFonts.label(t.gMuted).copyWith(letterSpacing: 2)),
      ),
      const SizedBox(width: 10),
      Expanded(child: DashedLine(color: t.gLine)),
    ]);
  }
}

class _Station extends ConsumerWidget {
  const _Station({
    required this.stopId,
    required this.no,
    required this.state,
    required this.stars,
    required this.isNew,
    required this.landing,
    required this.onTap,
  });

  final String stopId;
  final int no;
  final StopState state;
  final int stars;
  final bool isNew;
  final bool landing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final tag = Localizations.localeOf(context).toLanguageTag();
    final v = ref.watch(stopViewProvider(stopId)).value;
    final now = state == StopState.current;
    final locked = state == StopState.locked;
    final size = now ? 92.0 : 70.0;
    final discColor = locked ? t.lockedBg : (t.paper == Colors.white ? Colors.white : t.paper);
    final ink = locked ? t.gMuted : t.ink;
    final Border border = switch (state) {
      StopState.current => Border.all(color: t.nowRing, width: 4),
      StopState.cleared => Border.all(color: t.accent, width: 3),
      StopState.open => Border.all(color: t.accent, width: 2),
      StopState.locked => Border.all(color: t.gLine, width: 2),
    };
    final name = v?.stop.nameFor(tag) ?? stopId;
    Widget disc = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: discColor,
        shape: BoxShape.circle,
        border: border,
        boxShadow: [
          if (now) BoxShadow(color: t.accent.withValues(alpha: .18), spreadRadius: 6),
          if (!locked) ...paperShadowSm,
        ],
      ),
      child: Center(
        child: v?.svg == null
            ? GIcon(GIcons.flag, size: 24, color: ink)
            : SvgPicture.string(v!.svg!, width: now ? 62 : 46, height: now ? 62 : 46, theme: SvgTheme(currentColor: ink)),
      ),
    );
    disc = Stack(clipBehavior: Clip.none, children: [
      disc,
      if (now && !landing)
        Positioned(
          left: -14,
          top: -10,
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: t.accent, shape: BoxShape.circle, boxShadow: paperShadowSm),
              child: Center(child: GIcon(GIcons.plane, size: 20, color: Colors.white)),
            ),
          ),
        ),
      if (state == StopState.cleared)
        Positioned(
          right: -4,
          top: -4,
          child: Transform.rotate(
            angle: -10 * math.pi / 180,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(color: t.accent, shape: BoxShape.circle),
              child: GIcon(GIcons.check, size: 15, color: Colors.white),
            ),
          ),
        ),
      if (isNew)
        Positioned(
          right: -10,
          bottom: -2,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: t.accent, borderRadius: BorderRadius.circular(8)),
            child: Text(l.newBadge, style: GFonts.label(Colors.white, size: 9)),
          ),
        ),
    ]);
    final body = Column(mainAxisSize: MainAxisSize.min, children: [
      disc,
      const SizedBox(height: 4),
      Text(l.stopNo(no.toString().padLeft(2, '0')).toUpperCase(), style: GFonts.label(t.gMuted)),
      Text(name,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, height: 1.2, fontWeight: FontWeight.w700, color: locked ? t.gMuted : t.gInk)),
      Text(v?.stop.name['ko'] ?? '', style: GFonts.korean(size: 12, weight: FontWeight.w400, color: t.gMuted)),
      const SizedBox(height: 4),
      if (now && !landing)
        Container(
          height: 22,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: t.navy == Colors.white ? const Color(0xFF14213D) : t.navy,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(l.nextTag.toUpperCase(), style: GFonts.label(t.gold, size: 9)),
          ]),
        )
      else if (state == StopState.cleared)
        Stars(stars),
    ]);
    return Semantics(
      button: onTap != null,
      label: onTap != null ? l.flyTo(name) : null,
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: body),
    );
  }
}

class _PathPainter extends CustomPainter {
  _PathPainter({
    required this.all,
    required this.flownUpTo,
    required this.free,
    required this.leg,
    required this.legProgress,
    required this.todo,
    required this.accent,
    required this.legColor,
  });

  final List<Offset> all;
  final int flownUpTo;
  final bool free;
  final Path? leg;
  final double legProgress;
  final Color todo;
  final Color accent;
  final Color legColor;

  @override
  void paint(Canvas canvas, Size size) {
    final dotted = Paint()
      ..color = todo
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final m in _Layout.curve(all).computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 11) {
        final p = m.getTangentForOffset(d)!.position;
        canvas.drawPoints(ui.PointMode.points, [p], dotted);
      }
    }
    final solid = Paint()
      ..color = free ? accent.withValues(alpha: .55) : accent
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    if (flownUpTo > 0) canvas.drawPath(_Layout.curve(all.sublist(0, flownUpTo + 1)), solid);
    final l = leg;
    if (l != null) {
      final m = l.computeMetrics().firstOrNull;
      if (m != null) {
        canvas.drawPath(
            m.extractPath(0, m.length * legProgress),
            Paint()
              ..color = legColor
              ..strokeWidth = 3.5
              ..strokeCap = StrokeCap.round
              ..style = PaintingStyle.stroke);
      }
    }
  }

  @override
  bool shouldRepaint(_PathPainter old) => true;
}

class _Flyer extends StatelessWidget {
  const _Flyer({required this.leg, required this.progress});

  final Path leg;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final m = leg.computeMetrics().firstOrNull;
    if (m == null) return const SizedBox.shrink();
    final tan = m.getTangentForOffset(m.length * progress)!;
    final angle = math.atan2(tan.vector.dy, tan.vector.dx) + math.pi / 2;
    return Positioned(
      left: tan.position.dx - 17,
      top: tan.position.dy - 17,
      child: Transform.rotate(
        angle: angle,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(color: context.tokens.accent, shape: BoxShape.circle, boxShadow: paperShadowSm),
          child: Center(child: GIcon(GIcons.plane, size: 20, color: Colors.white)),
        ),
      ),
    );
  }
}
