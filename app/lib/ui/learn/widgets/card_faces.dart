import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../common/chips.dart';
import '../../common/ganpan_icons.dart';
import '../../common/more_below.dart';
import '../../common/pack_image.dart';
import '../../common/paper.dart';
import '../../common/sign_photo.dart';
import '../../common/tokens.dart';
import '../../common/typography.dart';
import '../../settings/credits_screen.dart';
import '../learn_controller.dart';

/// 카드 앞면: 에어메일 엽서(사진, 카테고리 꼬리표, 질문, 우표, 소인). PRD FR-SWIPE-01.
class PostcardFront extends StatelessWidget {
  const PostcardFront({super.key, required this.view, required this.onStar});

  final CardView view;
  final VoidCallback? onStar;

  /// 카드는 고정 비율 종이라 글자를 1.4배까지만 키운다(시스템 200%에서도 넘치지 않게, NFR-A11Y-01).
  @override
  Widget build(BuildContext context) =>
      MediaQuery.withClampedTextScaling(maxScaleFactor: 1.4, child: Builder(builder: _build));

  Widget _build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final e = view.entry;
    final question = view.category.kind == CategoryKind.sign ? l.qSign : l.qPlace;
    final zh = locale.startsWith('zh');
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), boxShadow: paperShadow),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: CustomPaint(
              painter: AirmailPainter(accent: t.accent, paper: t.paper, air: t.air),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: DecoratedBox(
                  decoration: BoxDecoration(color: t.paper, borderRadius: BorderRadius.circular(14)),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: LayoutBuilder(builder: (context, box) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Stack(children: [
                            Positioned.fill(
                              child: view.image == null
                                  ? _NoPhoto(keyword: e.keyword)
                                  : SignPhoto(image: view.photo ?? packImage(view.image!.path), box: view.image!.keywordBox),
                            ),
                            Positioned(left: 10, top: 12, child: _CategoryTag(view.category.nameFor(locale))),
                            if (view.image?.source == ImageSource.cc || view.image?.source == ImageSource.edited)
                              Positioned(
                                right: 4,
                                bottom: 4,
                                child: IconButton(
                                  key: const ValueKey('photo-info'),
                                  tooltip: AppLocalizations.of(context).photoInfo,
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => showPhotoInfo(context, view.image!),
                                  icon: const Icon(Icons.info_outline, size: 18, color: Colors.white,
                                      shadows: [Shadow(color: Color(0xAA000000), blurRadius: 4)]),
                                ),
                              ),
                          ]),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // 보통은 제 높이 그대로, 큰 글자·작은 화면이라 카드 절반을 넘으면 줄여 넣는다(NFR-A11Y-01)
                      ConstrainedBox(constraints: BoxConstraints(maxHeight: box.maxHeight * 0.5), child: LayoutBuilder(builder: (context, c) => FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topLeft,
                        child: SizedBox(width: c.maxWidth, child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 96),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 112),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(l.spotted,
                                style: TextStyle(
                                    fontFamily: zh ? GFonts.body : GFonts.hand,
                                    fontSize: zh ? 14 : 24,
                                    height: 1,
                                    color: t.air)),
                            const SizedBox(height: 3),
                            Text(question,
                                style: zh
                                    ? TextStyle(fontSize: 19, fontWeight: FontWeight.w700, height: 1.3, color: t.ink)
                                    : TextStyle(fontFamily: GFonts.hand, fontSize: 31, height: 1, color: t.ink)),
                            const SizedBox(height: 5),
                            Row(children: [
                              GIcon(GIcons.flip, size: 14, color: t.inkSoft),
                              const SizedBox(width: 6),
                              Flexible(child: Text(l.tapFlip, style: TextStyle(fontSize: 13, color: t.inkSoft))),
                            ]),
                          ]),
                        ),
                      )),
                      ))),
                    ])),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      Positioned(right: 2, bottom: 74, child: _Postmark(color: t.ink)),
      Positioned(right: 16, bottom: 100, child: _PostageStamp(categoryId: view.category.id, accent: t.accent)),
      Positioned(top: 26, right: 26, child: StarButton(on: view.favorite, onTap: onStar)),
    ]);
  }
}

class _NoPhoto extends StatelessWidget {
  const _NoPhoto({required this.keyword});

  final String keyword;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: const Color(0xFF2B3446),
        child: Center(
          child: Text(keyword, style: GFonts.korean(size: 44, color: Colors.white)),
        ),
      );
}

class _CategoryTag extends StatelessWidget {
  const _CategoryTag(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Transform.rotate(
      angle: -6 * math.pi / 180,
      child: Container(
        height: 28,
        padding: const EdgeInsets.fromLTRB(8, 0, 12, 0),
        decoration: BoxDecoration(
          color: t.tag,
          borderRadius: const BorderRadius.horizontal(left: Radius.circular(4), right: Radius.circular(14)),
          boxShadow: const [BoxShadow(color: Color(0x4D14213D), offset: Offset(0, 2), blurRadius: 6)],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: t.tagInk, width: 2)),
          ),
          const SizedBox(width: 6),
          Text(name.toUpperCase(), style: GFonts.label(t.tagInk)),
        ]),
      ),
    );
  }
}

/// 톱니 우표(카테고리 그림).
class _PostageStamp extends StatelessWidget {
  const _PostageStamp({required this.categoryId, required this.accent});

  final String categoryId;
  final Color accent;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Transform.rotate(
          angle: 5 * math.pi / 180,
          child: Container(
            width: 76,
            height: 88,
            decoration: const ShapeDecoration(
              color: Colors.white,
              shape: _PerforatedBorder(),
              shadows: [BoxShadow(color: Color(0x5914213D), offset: Offset(0, 3), blurRadius: 4)],
            ),
            padding: const EdgeInsets.all(6),
            child: Container(
              color: accent,
              padding: const EdgeInsets.fromLTRB(0, 4, 0, 3),
              child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                // 장식 글자라 시스템 글자 크기를 따르지 않는다(우표 틀이 고정 크기)
                Text('KOREA', textScaler: TextScaler.noScaling, style: GFonts.label(Colors.white, size: 8)),
                SvgPicture.string(GIcons.categorySvg(categoryId), width: 30, height: 30),
                Text('₩500', textScaler: TextScaler.noScaling, style: GFonts.label(Colors.white, size: 8)),
              ]),
            ),
          ),
        ),
      );
}

/// 가장자리에 반원 홈이 파인 우표 모양.
class _PerforatedBorder extends ShapeBorder {
  const _PerforatedBorder();

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => getOuterPath(rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final base = Path()..addRect(rect);
    final holes = Path();
    const step = 9.0, r = 2.9;
    for (var x = rect.left + 4.5; x < rect.right; x += step) {
      holes
        ..addOval(Rect.fromCircle(center: Offset(x, rect.top), radius: r))
        ..addOval(Rect.fromCircle(center: Offset(x, rect.bottom), radius: r));
    }
    for (var y = rect.top + 4.5; y < rect.bottom; y += step) {
      holes
        ..addOval(Rect.fromCircle(center: Offset(rect.left, y), radius: r))
        ..addOval(Rect.fromCircle(center: Offset(rect.right, y), radius: r));
    }
    return Path.combine(PathOperation.difference, base, holes);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;
}

/// 소인: 물결선과 날짜 원.
class _Postmark extends StatelessWidget {
  const _Postmark({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final date = '${now.month.toString().padLeft(2, '0')}·${now.day.toString().padLeft(2, '0')}';
    final hex = '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    return IgnorePointer(
      child: Opacity(
        opacity: .7,
        child: SvgPicture.string(
          '<svg viewBox="0 0 130 70"><g fill="none" stroke="$hex"><circle cx="96" cy="34" r="26" stroke-width="2"/>'
          '<circle cx="96" cy="34" r="20"/><path stroke-width="2" d="M0 22q8-6 16 0t16 0 16 0 16 0M0 34q8-6 16 0t16 0 16 0 16 0M0 46q8-6 16 0t16 0 16 0 16 0"/></g>'
          '<g fill="$hex" font-family="IBMPlexMono" font-weight="700" text-anchor="middle"><text x="96" y="31" font-size="8">KOREA</text>'
          '<text x="96" y="42" font-size="8">$date</text></g></svg>',
          width: 124,
          height: 64,
        ),
      ),
    );
  }
}

/// ☆ 버튼(48dp 터치 영역, 카드 탭과 분리, 켤 때 1.0 → 1.3 → 1.0).
class StarButton extends StatefulWidget {
  const StarButton({super.key, required this.on, required this.onTap, this.onBand = false});

  final bool on;
  final VoidCallback? onTap;

  /// 비자 띠 위(투명 배경, 흰 아이콘).
  final bool onBand;

  @override
  State<StarButton> createState() => _StarButtonState();
}

class _StarButtonState extends State<StarButton> with SingleTickerProviderStateMixin {
  late final _pop = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));

  @override
  void didUpdateWidget(StarButton old) {
    super.didUpdateWidget(old);
    if (widget.on && !old.on) _pop.forward(from: 0);
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final color = widget.on ? t.fav : (widget.onBand ? Colors.white : t.ink);
    return Semantics(
      button: true,
      toggled: widget.on,
      label: l.favorite,
      child: GestureDetector(
        key: const ValueKey('star'),
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: SizedBox(
          width: 48,
          height: widget.onBand ? 34 : 48,
          child: Center(
            child: Container(
              width: widget.onBand ? 44 : 44,
              height: widget.onBand ? 34 : 44,
              decoration: widget.onBand
                  ? null
                  : BoxDecoration(
                      color: t.paper,
                      shape: BoxShape.circle,
                      boxShadow: const [BoxShadow(color: Color(0x4014213D), offset: Offset(0, 2), blurRadius: 6)],
                    ),
              child: Center(
                child: AnimatedBuilder(
                  animation: _pop,
                  builder: (context, child) =>
                      Transform.scale(scale: 1 + 0.3 * math.sin(math.pi * _pop.value), child: child),
                  child: GIcon(widget.on ? GIcons.starFilled : GIcons.star, size: widget.onBand ? 20 : 22, color: color),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 카드 뒷면: 비자 페이지(정답, 읽는 법·실제 발음, 이 문장 말하기, 출처). PRD FR-SWIPE-02.
class VisaBack extends StatelessWidget {
  const VisaBack({
    super.key,
    required this.view,
    required this.visaNo,
    required this.onStar,
    required this.onSpeakKeyword,
    required this.onSpeakSentence,
    this.fill = true,
  });

  final CardView view;

  /// true: 주어진 높이를 채우고 넘치면 카드 안에서 스크롤(학습 카드). false: 내용 높이만큼(시트가 통째로 스크롤, QA M7).
  final bool fill;

  /// 회차 안 번호. 카메라 상세 시트처럼 번호가 없으면 null(번호·도장 생략).
  final int? visaNo;
  final VoidCallback? onStar;
  final VoidCallback? onSpeakKeyword;
  final VoidCallback? onSpeakSentence;

  static double keywordSize(String kw) {
    final n = kw.replaceAll(RegExp(r'\s'), '').length;
    return n <= 2 ? 60 : n == 3 ? 52 : n == 4 ? 42 : 34;
  }

  /// 카드는 고정 비율 종이라 글자를 1.4배까지만 키운다(시스템 200%에서도 넘치지 않게, NFR-A11Y-01).
  @override
  Widget build(BuildContext context) =>
      MediaQuery.withClampedTextScaling(maxScaleFactor: 1.4, child: Builder(builder: _build));

  Widget _build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final e = view.entry;
    final tr = e.translationFor(Localizations.localeOf(context).toLanguageTag());
    final img = view.image;
    const pad = EdgeInsets.fromLTRB(20, 20, 20, 16);
    final body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(e.keyword,
                          style: GFonts.korean(size: keywordSize(e.keyword), color: t.ink)
                              .copyWith(height: 1.05, letterSpacing: -.02 * keywordSize(e.keyword))),
                      const SizedBox(height: 4),
                      Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, runSpacing: 4, children: [
                        Text(tr.label, style: TextStyle(fontSize: 22, color: t.ink, fontWeight: FontWeight.w700)),
                        if (view.category.brand) const BrandTag(),
                      ]),
                    ]),
                  ),
                  if (visaNo != null) ...[
                    const SizedBox(width: 8),
                    RingStamp(center: '$visaNo'),
                  ],
                ]),
                const SizedBox(height: 18),
                _Section(
                  label: l.howSay,
                  labelColor: t.inkSoft,
                  button: _PlayButton(
                    icon: GIcons.speaker,
                    bg: t.playBg,
                    fg: t.playInk,
                    label: l.playPronunciation,
                    onTap: onSpeakKeyword,
                  ),
                  children: [
                    Text(e.romanization, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: t.ink)),
                    if (e.pronunciation != null) _SaidLine(entry: e, color: t.inkSoft, strong: t.ink),
                  ],
                ),
                const SizedBox(height: 18),
                _Section(
                  label: l.say,
                  labelColor: t.accent,
                  button: _PlayButton(
                    icon: GIcons.play,
                    bg: t.accent,
                    fg: Colors.white,
                    label: l.playSentence,
                    onTap: onSpeakSentence,
                    iconSize: 18,
                  ),
                  children: [
                    Text(e.sentenceKo, style: GFonts.korean(size: 20, color: t.ink)),
                    Text(tr.sentence, style: TextStyle(fontSize: 14.5, color: t.inkSoft)),
                  ],
                ),
                const SizedBox(height: 18),
                if (!view.hasClip) Text(l.deviceVoice, style: TextStyle(fontSize: 11, color: t.inkSoft)),
                if (img != null)
                  Text(img.source == ImageSource.user
                      ? l.photoLine(l.yourPhoto)
                      : img.source == ImageSource.drawn
                      ? l.drawnNote
                      : img.source == ImageSource.ai
                      ? l.aiNote
                      : l.photoLine([img.author, licenseLabel(img.license, l), if (img.source == ImageSource.edited) l.editedNote].nonNulls.where((x) => x.isNotEmpty).join(' · ')),
                      style: TextStyle(fontSize: 11, color: t.inkSoft)),
              ]);
    return DecoratedBox(
      decoration: BoxDecoration(color: t.paper, borderRadius: BorderRadius.circular(20), boxShadow: paperShadow),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            height: 34,
            color: t.band,
            padding: const EdgeInsets.only(left: 18, right: 4),
            child: Row(children: [
              Text('${l.visa.toUpperCase()} · ', style: GFonts.label(Colors.white)),
              Text('사증', style: GFonts.label(Colors.white).copyWith(locale: GFonts.ko)),
              const Spacer(),
              if (visaNo != null) Text('NO. ${visaNo.toString().padLeft(4, '0')}', style: GFonts.label(t.gold)),
              StarButton(on: view.favorite, onTap: onStar, onBand: true),
            ]),
          ),
          if (fill)
            Expanded(
              child: MoreBelowFade(
                color: t.paper,
                child: SingleChildScrollView(padding: pad, child: body),
              ),
            )
          else
            Padding(padding: pad, child: body),
        ]),
      ),
    );
  }
}

class _SaidLine extends StatelessWidget {
  const _SaidLine({required this.entry, required this.color, required this.strong});

  final SignEntry entry;
  final Color color;
  final Color strong;

  @override
  Widget build(BuildContext context) {
    final template = AppLocalizations.of(context).said('\u0001', '\u0002');
    final spans = <InlineSpan>[];
    for (final part in template.split(RegExp('(?=[\u0001\u0002])|(?<=[\u0001\u0002])'))) {
      if (part == '\u0001') {
        spans.add(TextSpan(text: entry.keyword, style: const TextStyle(locale: GFonts.ko)));
      } else if (part == '\u0002') {
        spans.add(TextSpan(
            text: entry.pronunciation,
            style: TextStyle(locale: GFonts.ko, fontWeight: FontWeight.w700, color: strong)));
      } else {
        spans.add(TextSpan(text: part));
      }
    }
    return Text.rich(TextSpan(style: TextStyle(fontSize: 14, color: color), children: spans));
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.label, required this.labelColor, required this.button, required this.children});

  final String label;
  final Color labelColor;
  final Widget button;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        DashedLine(color: context.tokens.line),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label.toUpperCase(), style: GFonts.label(labelColor, size: 11)),
              const SizedBox(height: 3),
              ...children,
            ]),
          ),
          const SizedBox(width: 14),
          button,
        ]),
      ]);
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({
    required this.icon,
    required this.bg,
    required this.fg,
    required this.label,
    required this.onTap,
    this.iconSize = 22,
  });

  final String icon;
  final Color bg;
  final Color fg;
  final String label;
  final VoidCallback? onTap;
  final double iconSize;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Center(child: GIcon(icon, size: iconSize, color: fg)),
          ),
        ),
      );
}

/// 라이선스 id → 표시 이름(CC-BY-SA-4.0 → CC BY-SA 4.0).
String? licenseLabel(String? id, AppLocalizations l) {
  if (id == null || id == 'own') return null;
  if (id == 'PD') return l.publicDomain;
  final m = RegExp(r'^(CC0|CC-BY-SA|CC-BY)-(\d\.\d)$').firstMatch(id);
  if (m == null) return id;
  return '${m[1]!.replaceFirst('CC-', 'CC ')} ${m[2]}';
}
