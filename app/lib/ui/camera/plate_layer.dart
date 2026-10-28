import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../l10n/app_localizations.dart';
import '../common/ganpan_icons.dart';
import '../providers.dart';
import 'camera_overlay_model.dart';

/// 번역 판 레이어(설계서 7.4, PRD FR-OVERLAY-01~05·07). 줄 고르기(LinePicker) → 판 글(OverlayPlanner)
/// → 글자 맞추기(TextFit) → 회전한 판. 꼭짓점은 화면 프레임마다 지수 이동 평균(α 0.35)으로 따라가고,
/// 새 판은 0.22초 동안 나타나며, 추적을 잃은 판은 0.3초 동안 사라진다.
class PlateLayer extends ConsumerStatefulWidget {
  const PlateLayer({super.key, required this.model, this.hidden = false, this.paused = false, this.onTap});

  final CameraOverlayModel model;

  /// 판을 탭했다(트랙 id, 원문, 그 판의 계획). 탭 영역은 판보다 위아래 8dp 넓다(설계서 7.4).
  final void Function(int trackId, String raw, PlatePlan plan)? onTap;

  /// 원문 보기(FR-OVERLAY-08): 판을 숨긴다(120ms).
  final bool hidden;

  /// 일시정지 프레임이면 줄 수 제한 없음(FR-CAM-07).
  final bool paused;

  @override
  ConsumerState<PlateLayer> createState() => _PlateLayerState();
}

class _Live {
  _Live(this.shown);

  String raw = '';
  List<Offset> shown;
  List<Offset> target = const [];
  PlatePlan plan = const NoPlate();
  PlateStyle style = PlateStyle.from(const []);
  FitResult? fit;

  /// [fit]을 맞출 때의 글자와 상자 크기. 같은 글자에 상자가 조금만 달라지면 다시 맞추지 않는다.
  String fitText = '';
  double fitW = 0, fitH = 0;
  double opacity = 0;
  bool gone = false;
}

class _PlateLayerState extends ConsumerState<PlateLayer> with SingleTickerProviderStateMixin {
  static const alpha = 0.35;
  static const fadeIn = Duration(milliseconds: 220);
  static const fadeOut = Duration(milliseconds: 300);

  final _live = <int, _Live>{};
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  Size _size = Size.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
    widget.model.addListener(_reconcile);
  }

  @override
  void didUpdateWidget(PlateLayer old) {
    super.didUpdateWidget(old);
    if (!identical(old.model, widget.model)) {
      old.model.removeListener(_reconcile);
      widget.model.addListener(_reconcile);
      _live.clear();
    }
    if (old.paused != widget.paused) _reconcile();
  }

  @override
  void dispose() {
    widget.model.removeListener(_reconcile);
    _ticker.dispose();
    super.dispose();
  }

  /// 모델이 바뀌면(프레임·풀이·번역) 보여줄 판과 목표 꼭짓점을 다시 정한다.
  void _reconcile() {
    final m = widget.model, image = m.imageSize;
    if (image == null || _size.isEmpty || !mounted) return;
    final view = ViewMapping.cover(image, _size.width, _size.height);
    final plans = <int, PlatePlan>{};
    final candidates = <PickCandidate>[];
    for (final t in m.tracks) {
      final plan = m.planFor(t);
      if (plan is NoPlate) continue;
      plans[t.id] = plan;
      candidates.add(PickCandidate(t.id, m.rawFor(t), t.quad, matched: m.resolutions[t.id] != null));
    }
    final shown = {for (final e in _live.entries) if (!e.value.gone) e.key};
    final picked = LinePicker.pick(candidates, view, maxLines: widget.paused ? null : 10, keep: shown);
    final keep = <int>{};
    for (final c in picked) {
      keep.add(c.id);
      final target = [for (final (x, y) in view.mapQuad(c.quad)) Offset(x, y)];
      final live = _live.putIfAbsent(c.id, () => _Live(target))
        ..raw = c.text
        ..target = target
        ..plan = plans[c.id]!
        ..style = m.styleFor(c.id)
        ..gone = false;
      if (live.plan case final TextPlate p) {
        final (w, h) = _dims(target);
        final text = _text(p, ref.read(categoriesProvider).value);
        // OCR 상자는 가만히 있어도 조금씩 달라진다. 그때마다 맞추면 글자 크기·줄바꿈이 계속 바뀌어(사용자 보고 10/27)
        // 글자가 같고 상자가 20% 안에서만 달라지면 전에 맞춘 대로 둔다.
        if (live.fit == null || text != live.fitText || !TextFit.sameBox(live.fitW, live.fitH, w, h)) {
          live
            ..fit = TextFit.fit(text, w, h, _measure)
            ..fitText = text
            ..fitW = w
            ..fitH = h;
        }
      }
    }
    for (final e in _live.entries) {
      if (!keep.contains(e.key)) e.value.gone = true;
    }
    _wake();
  }

  /// 판 글자. 상표(GS25·한솥) 줄은 뜻 뒤에 '· brand'를 붙인다(낱말 뜻으로 오해하지 않게, 사용자 결정 10/27).
  String _text(TextPlate p, CategoryCatalog? catalog) {
    final entry = p.entry;
    if (p.source != PlateSource.dictionary || entry == null || catalog == null) return p.text;
    if (!catalog.resolve(entry.categoryId).brand) return p.text;
    return '${p.text} · ${AppLocalizations.of(context).brandSuffix}';
  }

  static (double, double) _dims(List<Offset> q) => (
        ((q[1] - q[0]).distance + (q[2] - q[3]).distance) / 2,
        ((q[3] - q[0]).distance + (q[2] - q[1]).distance) / 2,
      );

  static const _plateFont = TextStyle(fontFamily: 'GanpanSansKR', fontWeight: FontWeight.w700, height: 1);

  static double _measure(String s, double size) {
    final tp = TextPainter(text: TextSpan(text: s, style: _plateFont.copyWith(fontSize: size)), textDirection: TextDirection.ltr)
      ..layout();
    return tp.width;
  }

  void _wake() {
    if (!_ticker.isActive) {
      _lastTick = Duration.zero;
      _ticker.start();
    }
    setState(() {});
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    var moving = false;
    final remove = <int>[];
    for (final e in _live.entries) {
      final l = e.value;
      l.shown = [
        for (var i = 0; i < 4; i++) Offset.lerp(l.shown[i], l.target[i], alpha)!,
      ];
      if ([for (var i = 0; i < 4; i++) (l.shown[i] - l.target[i]).distance].any((d) => d > 0.5)) moving = true;
      if (l.gone) {
        l.opacity = math.max(0, l.opacity - dt * 1e6 / fadeOut.inMicroseconds);
        if (l.opacity == 0) remove.add(e.key);
      } else if (l.opacity < 1) {
        l.opacity = math.min(1, l.opacity + dt * 1e6 / fadeIn.inMicroseconds);
      }
      if (l.gone ? l.opacity > 0 : l.opacity < 1) moving = true;
    }
    remove.forEach(_live.remove);
    if (!moving) _ticker.stop();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(categoriesProvider).value;
    return LayoutBuilder(builder: (context, box) {
      final size = box.biggest;
      if (size != _size) {
        _size = size;
        WidgetsBinding.instance.addPostFrameCallback((_) => _reconcile());
      }
      return AnimatedOpacity(
        key: const ValueKey('plate-layer'),
        opacity: widget.hidden ? 0 : 1,
        duration: const Duration(milliseconds: 120),
        child: IgnorePointer(
          ignoring: widget.hidden,
          child: Stack(clipBehavior: Clip.none, children: [
            for (final e in _live.entries)
              if (e.value.opacity > 0) _plate(e.key, e.value, catalog),
          ]),
        ),
      );
    });
  }

  Widget _plate(int id, _Live l, CategoryCatalog? catalog) {
    final q = l.shown;
    final center = (q[0] + q[1] + q[2] + q[3]) / 4;
    final angle = math.atan2(q[1].dy - q[0].dy, q[1].dx - q[0].dx);
    final (w, h) = _dims(q);

    Widget body;
    double bw = w, bh = h;
    switch (l.plan) {
      case TextPlate(:final entry, :final bookmark, :final underlineCategory):
        final text = _text(l.plan as TextPlate, catalog);
        final fit = l.fit ?? TextFit.fit(text, w, h, _measure);
        bw = fit.width;
        bh = fit.height;
        final cc = entry == null || catalog == null ? null : _color(catalog.resolve(underlineCategory ?? entry.categoryId).light);
        body = _TextPlateBox(
          key: ValueKey('plate-$id'),
          lines: fit.lines,
          size: fit.size,
          style: l.style,
          radius: math.max(2, h * 0.08),
          underline: underlineCategory == null ? null : cc,
          bookmark: bookmark ? (cc ?? Colors.white) : null,
          semantics: text,
        );
      case QuizMarker():
        body = _QuizBadge(key: ValueKey('quiz-$id'));
      case NoPlate():
        return const SizedBox.shrink();
    }
    const slop = 8.0;
    // 가장자리 간판이라도 판 글자가 화면 밖으로 나가지 않게 가로로 안쪽에 둔다(QA L4).
    final left = bw + 8 >= _size.width ? center.dx - bw / 2 : (center.dx - bw / 2).clamp(4.0, _size.width - bw - 4);
    return Positioned(
      left: left,
      top: center.dy - bh / 2 - slop,
      width: bw,
      height: bh + slop * 2,
      child: Opacity(
        opacity: l.opacity,
        child: Transform.rotate(
          angle: angle,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap == null || l.gone ? null : () => widget.onTap!(id, l.raw, l.plan),
            child: Padding(padding: const EdgeInsets.symmetric(vertical: slop), child: body),
          ),
        ),
      ),
    );
  }

  static Color _color(Rgb c) => Color.fromARGB(255, c.r, c.g, c.b);
}

class _TextPlateBox extends StatelessWidget {
  const _TextPlateBox({
    super.key,
    required this.lines,
    required this.size,
    required this.style,
    required this.radius,
    required this.semantics,
    this.underline,
    this.bookmark,
  });

  final List<String> lines;
  final double size;
  final PlateStyle style;
  final double radius;
  final String semantics;
  final Color? underline;
  final Color? bookmark;

  @override
  Widget build(BuildContext context) {
    final bg = Color.fromARGB((style.opacity * 255).round(), style.plate.r, style.plate.g, style.plate.b);
    final fg = Color.fromARGB(255, style.text.r, style.text.g, style.text.b);
    return Semantics(
      label: semantics,
      excludeSemantics: true,
      child: Stack(clipBehavior: Clip.none, fit: StackFit.expand, children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(radius),
            boxShadow: [BoxShadow(color: bg, blurRadius: 4, spreadRadius: 2)],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Stack(fit: StackFit.expand, children: [
              Center(
                child: Text(
                  lines.join('\n'),
                  textAlign: TextAlign.center,
                  maxLines: lines.length,
                  overflow: TextOverflow.clip,
                  softWrap: false,
                  // 크기는 TextFit이 판에 맞춰 이미 정했다. 시스템 글자 배율을 또 곱하면 잘린다(노트8 'Lunch box sho').
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(fontFamily: 'GanpanSansKR', fontWeight: FontWeight.w700, fontSize: size, height: 1.08, color: fg),
                ),
              ),
              if (underline != null)
                Positioned(left: 0, right: 0, bottom: 0, height: 3, child: ColoredBox(color: underline!)),
            ]),
          ),
        ),
        if (bookmark != null)
          Positioned(
            top: -8,
            right: -8,
            child: Container(
              key: const ValueKey('plate-book'),
              width: 17,
              height: 17,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: bookmark!, width: 1.5),
                boxShadow: const [BoxShadow(color: Color(0x73000000), blurRadius: 3, offset: Offset(0, 1))],
              ),
              alignment: Alignment.center,
              child: const GIcon(GIcons.book, size: 11, color: Color(0xFF14213D)),
            ),
          ),
      ]),
    );
  }
}

class _QuizBadge extends StatelessWidget {
  const _QuizBadge({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(color: Color(0xFFFFC21A), shape: BoxShape.circle),
          alignment: Alignment.center,
          child: const Text('?', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Color(0xFF14213D))),
        ),
      );
}
