import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ganpan_core/ganpan_core.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../common/chips.dart';
import '../common/ganpan_icons.dart';
import '../common/pack_image.dart';
import '../common/paper.dart';
import '../common/tokens.dart';
import '../common/typography.dart';
import '../learn/learn_controller.dart';
import '../learn/widgets/card_faces.dart';
import '../providers.dart';

/// 첫 실행 안내(설계서 7.6, PRD FR-ONBOARD-01·02, 디자인 B '폰 목업 스토리'): 4장 + 방문 경험 질문.
/// [replay]면 설정 → Show intro again(4장만, 질문 없음).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.replay = false});

  final bool replay;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pages = PageController();
  var _page = 0;
  VisitExperience? _visit;
  var _finishing = false;

  static const _intro = 4;
  int get _count => widget.replay ? _intro : _intro + 1;
  bool get _onQuestion => !widget.replay && _page == _intro;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int i) => _pages.animateToPage(i, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);

  void _skip() => widget.replay ? _close() : _go(_intro);

  void _close() => context.canPop() ? context.pop() : context.go('/settings');

  /// 질문 답(null = 건너뜀) 저장 → 1회차를 그 답으로 다시 짜고 학습으로(FR-ONBOARD-02).
  Future<void> _finish(VisitExperience? visit) async {
    if (_finishing) return;
    setState(() => _finishing = true);
    await ref.read(completeOnboardingProvider)(visit);
    ref.invalidate(profileProvider);
    await ref.read(learnControllerProvider.notifier).restart();
    if (mounted) context.go('/learn');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final pages = <Widget>[
      const _WelcomePage(),
      const _FlipPage(),
      const _RoutePage(),
      const _CameraPage(),
      if (!widget.replay) _QuestionPage(value: _visit, onChanged: (v) => setState(() => _visit = v)),
    ];
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _page > 0) _go(_page - 1);
      },
      child: Scaffold(
        body: GroundBackground(
          child: SafeArea(
            child: Column(children: [
              Expanded(
                child: PageView(
                  key: const ValueKey('onboarding-pages'),
                  controller: _pages,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: pages,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                child: Row(children: [
                  SizedBox(
                    width: 96,
                    child: TextButton(
                      key: const ValueKey('ob-skip'),
                      onPressed: _finishing ? null : (_onQuestion ? () => _finish(null) : _skip),
                      // 다크 바탕 아래쪽은 밝은 노을색이라 남색 글자(QA M5)
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF14213D) : t.gMuted,
                      ),
                      child: Text(l.obSkip),
                    ),
                  ),
                  Expanded(
                    child: Semantics(
                      label: l.obPage(_page + 1, _count),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        for (var i = 0; i < _count; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _page ? 18 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: i == _page ? t.navy : t.gLine,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ]),
                    ),
                  ),
                  SizedBox(
                    width: 96,
                    child: FilledButton(
                      key: const ValueKey('ob-next'),
                      onPressed: _finishing || (_onQuestion && _visit == null)
                          ? null
                          : _onQuestion
                              ? () => _finish(_visit)
                              : (widget.replay && _page == _intro - 1 ? _close : () => _go(_page + 1)),
                      style: FilledButton.styleFrom(
                        backgroundColor: t.cta,
                        foregroundColor: t.ctaInk,
                        shape: const StadiumBorder(),
                        padding: EdgeInsets.zero,
                      ),
                      child: Text(_onQuestion
                          ? l.obStart
                          : (widget.replay && _page == _intro - 1 ? l.obDone : l.obNext)),
                    ),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// 한 장의 틀: 위에 큰 제목과 한두 줄, 가운데 그림(폰 목업).
class _Page extends StatelessWidget {
  const _Page({required this.title, required this.body, required this.art, this.note});

  final String title;
  final String body;
  final Widget art;

  /// 본문 아래 덧붙이는 설명(2장: 상표 카드 BRAND 표시).
  final Widget? note;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(header: true, child: Text(title, style: TextStyle(fontSize: 26, height: 1.2, fontWeight: FontWeight.w700, color: t.gInk))),
        const SizedBox(height: 8),
        Text(body, style: TextStyle(fontSize: 15, height: 1.45, color: t.gMuted)),
        if (note != null) ...[const SizedBox(height: 10), note!],
        const SizedBox(height: 16),
        Expanded(child: ExcludeSemantics(child: art)),
      ]),
    );
  }
}

/// 휴대폰 목업 안에 실제 앱 위젯을 줄여 넣는다(터치 막음). 주변에 설명 칩.
class _Phone extends StatelessWidget {
  const _Phone({required this.screen, this.chips = const []});

  final Widget screen;
  final List<(Alignment, String, Color, Color)> chips;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return LayoutBuilder(builder: (context, c) {
      final h = c.maxHeight, w = (h * 0.5).clamp(0.0, c.maxWidth * 0.62);
      return Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
        Container(
          width: w,
          height: w * 2,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF14213D),
            borderRadius: BorderRadius.circular(w * 0.12),
            boxShadow: const [BoxShadow(color: Color(0x4014213D), blurRadius: 18, offset: Offset(0, 8))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(w * 0.1),
            child: IgnorePointer(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(width: 360, height: 720, child: ColoredBox(color: t.paperAlt, child: screen)),
              ),
            ),
          ),
        ),
        for (final (a, text, bg, fg) in chips)
          Align(
            alignment: a,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [BoxShadow(color: Color(0x3314213D), blurRadius: 8, offset: Offset(0, 3))],
              ),
              child: Text(text, style: GFonts.label(fg, size: 11)),
            ),
          ),
      ]);
    });
  }
}

class _WelcomePage extends ConsumerWidget {
  const _WelcomePage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value;
    final current = settings?.uiLanguage ?? (Localizations.localeOf(context).languageCode == 'zh' ? 'zh-Hans' : 'en');
    Future<void> pick(String code) async {
      final Settings s = await ref.read(settingsProvider.future);
      await ref.read(settingsProvider.notifier).save(s.copyWith(uiLanguage: () => code));
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Spacer(),
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: SvgPicture.asset('assets/brand/icon.svg', width: 120, height: 120, excludeFromSemantics: true),
          ),
        ),
        const SizedBox(height: 28),
        Semantics(
          header: true,
          child: Text(l.ob1Title,
              textAlign: TextAlign.center, style: TextStyle(fontSize: 28, height: 1.2, fontWeight: FontWeight.w700, color: t.gInk)),
        ),
        const SizedBox(height: 10),
        Text(l.ob1Body, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, height: 1.45, color: t.gMuted)),
        const SizedBox(height: 28),
        Text(l.obLang.toUpperCase(), textAlign: TextAlign.center, style: GFonts.label(t.gMuted, size: 11)),
        const SizedBox(height: 8),
        Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
          GChip(key: const ValueKey('ob-lang-en'), label: 'English', selected: current == 'en', onTap: () => pick('en')),
          GChip(key: const ValueKey('ob-lang-zh'), label: '简体中文', selected: current == 'zh-Hans', onTap: () => pick('zh-Hans')),
        ]),
        const Spacer(flex: 2),
      ]),
    );
  }
}

/// 2장: 실제 학습 카드 앞면 + 뒤집기·밀기 칩.
class _FlipPage extends ConsumerWidget {
  const _FlipPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final view = ref.watch(cardViewProvider(_sampleEntry)).value;
    return _Page(
      title: l.ob2Title,
      body: l.ob2Body,
      // 상표 이름 카드는 뜻이 '어떤 곳'이고 BRAND로 표시된다고 미리 알린다(사용자 결정 10/27)
      note: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(padding: EdgeInsets.only(top: 1), child: BrandTag()),
        const SizedBox(width: 8),
        Expanded(child: Text(l.obBrand, style: TextStyle(fontSize: 13.5, height: 1.4, color: t.gMuted))),
      ]),
      art: _Phone(
        screen: GroundBackground(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 70, 16, 120),
            child: view == null ? const SizedBox.expand() : PostcardFront(view: view, onStar: null),
          ),
        ),
        chips: [
          (const Alignment(0, -0.92), l.ob2Flip, t.navy, Theme.of(context).colorScheme.onPrimary),
          (const Alignment(-1, 0.55), l.ob2Again, t.accent, Colors.white),
          (const Alignment(1, 0.8), l.ob2Got, t.good, Colors.white),
        ],
      ),
    );
  }
}

/// 3장: 회차 진행선(10칸)과 비행기.
class _RoutePage extends StatelessWidget {
  const _RoutePage();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    return _Page(
      title: l.ob3Title,
      body: l.ob3Body,
      art: _Phone(
        screen: GroundBackground(
          skyline: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 80, 20, 0),
            child: Column(children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                decoration: BoxDecoration(color: t.paper, borderRadius: BorderRadius.circular(18)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${l.round.toUpperCase()} 02', style: GFonts.label(t.accent, size: 12)),
                  const SizedBox(height: 14),
                  Row(children: [
                    for (var i = 0; i < 10; i++) ...[
                      Expanded(
                        child: Container(
                          height: 10,
                          decoration: BoxDecoration(color: i < 6 ? t.accent : t.line, shape: BoxShape.circle),
                        ),
                      ),
                      if (i == 5) GIcon(GIcons.plane, size: 22, color: t.navy),
                    ],
                  ]),
                  const SizedBox(height: 14),
                  Text('→ 인천 차이나타운', style: GFonts.korean(size: 16, color: t.ink)),
                ]),
              ),
            ]),
          ),
        ),
        chips: [(const Alignment(0.95, 0.35), '10 × ✓ = ✈', t.navy, Theme.of(context).colorScheme.onPrimary)],
      ),
    );
  }
}

/// 4장: 실제 간판 사진 위에 번역 판.
class _CameraPage extends ConsumerWidget {
  const _CameraPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final img = ref.watch(cardViewProvider(_sampleEntry)).value?.image;
    final box = img?.keywordBox;
    return _Page(
      title: l.ob4Title,
      body: l.ob4Body,
      art: _Phone(
        screen: ColoredBox(
          color: Colors.black,
          child: img == null ? const SizedBox.expand() : _PhotoWithPlate(image: packImage(img.path), box: box, plate: l.ob4Plate),
        ),
        chips: [(const Alignment(0, 0.92), '📷 → ${l.ob4Plate}', t.navy, Theme.of(context).colorScheme.onPrimary)],
      ),
    );
  }
}

/// 사진을 화면 높이에 맞추고, 키워드 상자가 가로 가운데 오게 옮긴 뒤 그 자리에 번역 판을 얹는다.
class _PhotoWithPlate extends StatefulWidget {
  const _PhotoWithPlate({required this.image, required this.box, required this.plate});

  final ImageProvider image;
  final NormRect? box;
  final String plate;

  @override
  State<_PhotoWithPlate> createState() => _PhotoWithPlateState();
}

class _PhotoWithPlateState extends State<_PhotoWithPlate> {
  Size? _size;
  ImageStream? _stream;
  late final _listener = ImageStreamListener((info, _) {
    if (mounted) setState(() => _size = Size(info.image.width.toDouble(), info.image.height.toDouble()));
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stream?.removeListener(_listener);
    _stream = widget.image.resolve(createLocalImageConfiguration(context))..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = _size;
    if (size == null) return const SizedBox.expand();
    return LayoutBuilder(builder: (context, c) {
      final h = c.maxHeight, w = h * size.width / size.height;
      final box = widget.box;
      final center = box == null ? 0.5 : box.x + box.w / 2;
      final dx = (c.maxWidth / 2 - center * w).clamp(c.maxWidth - w, 0.0);
      return Stack(clipBehavior: Clip.hardEdge, children: [
        Positioned(left: dx, top: 0, width: w, height: h, child: Image(image: widget.image, fit: BoxFit.fill)),
        if (box != null)
          Positioned(
            left: dx + box.x * w - 6,
            top: box.y * h - 4,
            width: box.w * w + 12,
            height: box.h * h + 8,
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)),
              child: FittedBox(
                fit: BoxFit.contain,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(widget.plate, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF14213D))),
                ),
              ),
            ),
          ),
      ]);
    });
  }
}

/// 질문(FR-ONBOARD-02): 라디오 3개, Start는 고르면 켜진다. 건너뛰기는 아래 Skip.
class _QuestionPage extends StatelessWidget {
  const _QuestionPage({required this.value, required this.onChanged});

  final VisitExperience? value;
  final ValueChanged<VisitExperience> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Spacer(),
        Semantics(
          header: true,
          child: Text(l.obQ, style: TextStyle(fontSize: 26, height: 1.2, fontWeight: FontWeight.w700, color: t.gInk)),
        ),
        const SizedBox(height: 8),
        Text(l.obQBody, style: TextStyle(fontSize: 15, height: 1.45, color: t.gMuted)),
        const SizedBox(height: 24),
        RadioGroup<VisitExperience>(
          groupValue: value,
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
          child: Column(children: [
            for (final (v, label) in [
              (VisitExperience.first, l.vs_first),
              (VisitExperience.once, l.vs_once),
              (VisitExperience.repeat, l.vs_repeat),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: t.paper,
                  shape: StadiumBorder(side: BorderSide(color: value == v ? t.navy : t.line, width: 2)),
                  child: RadioListTile<VisitExperience>(
                    key: ValueKey('ob-visit-${v.name}'),
                    value: v,
                    activeColor: t.navy,
                    shape: const StadiumBorder(),
                    title: Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: t.ink)),
                  ),
                ),
              ),
          ]),
        ),
        const Spacer(flex: 2),
      ]),
    );
  }
}

/// 안내 그림에 쓰는 실제 항목(사진·키워드 상자가 있는 기본 표지).
const _sampleEntry = 'yakguk';
