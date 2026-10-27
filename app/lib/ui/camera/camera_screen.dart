import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../l10n/app_localizations.dart';
import '../common/ganpan_icons.dart';
import '../common/paper.dart';
import '../common/tokens.dart';
import '../common/typography.dart';
import '../providers.dart';
import 'camera_session.dart';
import 'plate_layer.dart';
import 'quiz_sheet.dart';
import 'sign_sheets.dart';

/// Camera 탭(설계서 7.4): 권한 설명·거부 처리, 프리뷰, 생명주기, 번역 판, 원문 버튼, 모델 배너.
/// 탭이 보이고(TickerMode) 앱이 앞에 있을 때만 카메라를 연다.
class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen> with WidgetsBindingObserver {
  late final CameraSession _session = CameraSession(
    permission: ref.read(cameraPermissionProvider),
    feeds: ref.read(cameraFeedFactoryProvider),
    recognizers: ref.read(signTextRecognizerFactoryProvider),
    resolve: ref.read(resolveSignTextProvider),
    translator: ref.read(textTranslatorProvider),
    translate: ref.read(translateLineProvider),
    ensureModel: ref.read(ensureTranslationModelProvider),
  );
  ValueListenable<TickerModeData>? _tabVisible;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final s = WidgetsBinding.instance.lifecycleState;
    _foreground = s == null || s == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _session.lang = Localizations.localeOf(context).languageCode == 'zh' ? 'zh' : 'en';
    final v = TickerMode.getValuesNotifier(context);
    if (!identical(v, _tabVisible)) {
      _tabVisible?.removeListener(_sync);
      _tabVisible = v..addListener(_sync);
      _sync();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _sync();
  }

  void _sync() {
    if ((_tabVisible?.value.enabled ?? true) && _foreground) {
      _session.activate();
    } else {
      _session.deactivate();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tabVisible?.removeListener(_sync);
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ms = ref.watch(settingsProvider).value?.stableMs;
    if (ms != null) _session.stableFor = Duration(milliseconds: ms);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: ListenableBuilder(
          listenable: _session,
          builder: (context, _) => switch (_session.phase) {
            CameraPhase.running => _Running(session: _session),
            CameraPhase.idle => _IdleView(session: _session),
            CameraPhase.permissionNeeded || CameraPhase.requesting => _PermissionView(session: _session),
            CameraPhase.error => _ErrorView(session: _session),
            CameraPhase.off || CameraPhase.checking || CameraPhase.initializing => const SizedBox.expand(),
          },
        ),
      ),
    );
  }
}

class _Running extends StatefulWidget {
  const _Running({required this.session});

  final CameraSession session;

  @override
  State<_Running> createState() => _RunningState();
}

class _RunningState extends State<_Running> {
  /// 이만큼 조작이 없으면 카메라를 닫는다(FR-CAM-08, 배터리).
  static const idleAfter = Duration(minutes: 2);
  Timer? _idleTimer;

  @override
  void initState() {
    super.initState();
    _touch();
  }

  void _touch() {
    _idleTimer?.cancel();
    _idleTimer = Timer(idleAfter, widget.session.goIdle);
  }

  /// 원문 보기: 누르고 있는 동안([_peek]) 또는 짧게 탭해 켠 동안([_origOn]) 판을 숨긴다(FR-OVERLAY-08).
  /// 0.25초 넘게 누르면 '누르고 있기', 그보다 짧으면 탭(토글).
  bool _peek = false;
  bool _origOn = false;
  bool _held = false;
  Timer? _holdTimer;

  void _origDown() {
    _holdTimer?.cancel();
    _held = false;
    _holdTimer = Timer(const Duration(milliseconds: 250), () => _held = true);
    setState(() => _peek = true);
  }

  void _origUp() {
    if (!_peek) return;
    _holdTimer?.cancel();
    setState(() {
      _peek = false;
      if (!_held) _origOn = !_origOn;
    });
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _idleTimer?.cancel();
    super.dispose();
  }

  /// 판 탭 → 학습 간판은 상세 시트, 기계 번역은 간단 시트(FR-OVERLAY-06).
  void _openSheet(int trackId, String raw, PlatePlan plan) {
    final model = widget.session.overlay.value;
    final match = model?.resolutions[trackId]?.match;
    final mt = model?.translations[trackId];
    final lang = widget.session.lang;
    // 탭한 순간의 프레임에서 사진을 잘라 둔다(덱 추가·나중에 보기에서 쓴다, 실패하면 사진 없이).
    final box = model?.tracks.where((t) => t.id == trackId).firstOrNull?.quad.bounds;
    final capture = widget.session.photoCapture;
    final photo = box == null || capture == null ? null : capture.capture(box).catchError((_) => null);
    switch (plan) {
      case TextPlate(:final entry?, tap: PlateTap.detail):
        ProviderScope.containerOf(context, listen: false).read(studyRepositoryProvider).bumpCounter(StatCounters.cameraDetailOpened);
        showSignSheet(context,
            DetailPage(entryId: entry.id, raw: raw, match: match, translation: mt, photo: photo), lang: lang);
      case TextPlate(:final text, tap: PlateTap.simple):
        showSignSheet(context, MachinePage(raw: raw, translation: text, photo: photo), lang: lang);
      case QuizMarker(:final entry):
        showQuizSheet(context, entryId: entry.id, raw: raw, photo: photo);
      case TextPlate() || NoPlate():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final hidden = _peek || _origOn;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _touch(),
      child: Stack(fit: StackFit.expand, children: [
        session.feed!.preview(),
        ValueListenableBuilder(
          valueListenable: session.paused,
          builder: (context, paused, _) => ValueListenableBuilder(
            valueListenable: session.overlay,
            builder: (context, model, _) => model == null
                ? const SizedBox.shrink()
                : PlateLayer(model: model, hidden: hidden, paused: paused, onTap: _openSheet),
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: SafeArea(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _TopBar(session: session),
              ValueListenableBuilder(
                valueListenable: session.quiz,
                builder: (context, quiz, _) => quiz ? const SizedBox.shrink() : _ModelBanner(session: session),
              ),
            ]),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: _BottomBar(
            session: session,
            original: hidden,
            onOrigDown: _origDown,
            onOrigUp: _origUp,
          ),
        ),
      ]),
    );
  }
}

/// 위 줄: 왼쪽 Quiz 토글(FR-QUIZ-01), 오른쪽 손전등·일시정지(FR-CAM-07).
class _TopBar extends StatelessWidget {
  const _TopBar({required this.session});

  final CameraSession session;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget button(String key, String tip, bool on, IconData icon, VoidCallback onTap) => Semantics(
          button: true,
          toggled: on,
          label: tip,
          child: GestureDetector(
            key: ValueKey(key),
            onTap: onTap,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: on ? const Color(0xFFFFC21A) : Colors.black45, shape: BoxShape.circle),
              child: Icon(icon, size: 20, color: on ? const Color(0xFF14213D) : Colors.white),
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
      child: Row(children: [
        ValueListenableBuilder(
          valueListenable: session.quiz,
          builder: (context, on, _) => _QuizToggle(on: on, label: l.camQuiz, onTap: session.toggleQuiz),
        ),
        const Spacer(),
        ValueListenableBuilder(
          valueListenable: session.torch,
          builder: (context, on, _) =>
              button('cam-flash', l.camFlash, on, on ? Icons.flash_on : Icons.flash_off, session.toggleTorch),
        ),
        const SizedBox(width: 8),
        ValueListenableBuilder(
          valueListenable: session.paused,
          builder: (context, on, _) =>
              button('cam-pause', on ? l.camResume : l.camPause, on, on ? Icons.play_arrow : Icons.pause, session.togglePause),
        ),
      ]),
    );
  }
}

/// 2분 무조작으로 카메라를 닫은 화면. 어디든 탭하면 다시 켠다(FR-CAM-08).
class _IdleView extends StatelessWidget {
  const _IdleView({required this.session});

  final CameraSession session;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: session.activate,
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.pause_circle_outline, size: 56, color: Colors.white70),
          const SizedBox(height: 12),
          Text(l.camIdleTitle, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 4),
          Text(l.camIdleTap, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }
}

/// 아래 줄: 안내, Google 번역 출처(기계 번역 판이 있을 때, FR-OVERLAY-09·MT-07), 원문 버튼.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.session, required this.original, required this.onOrigDown, required this.onOrigUp});

  final CameraSession session;
  final bool original;
  final VoidCallback onOrigDown;
  final VoidCallback onOrigUp;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xB3000000)]),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 24, 14, 14),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ValueListenableBuilder(
            valueListenable: session.overlay,
            builder: (context, model, hint) => model == null
                ? hint!
                : ListenableBuilder(
                    listenable: model,
                    // 판이 떠 있으면 "Point at a sign"은 숨긴다(퀴즈 안내는 그대로, QA L4)
                    builder: (context, _) => Visibility(
                      visible: !model.hasPlate || session.quiz.value,
                      maintainSize: true,
                      maintainAnimation: true,
                      maintainState: true,
                      child: hint!,
                    ),
                  ),
            child: DecoratedBox(
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ValueListenableBuilder(
                  valueListenable: session.quiz,
                  builder: (context, quiz, _) => Text(quiz ? l.quizHint : l.camAim,
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: session.overlay,
                builder: (context, model, _) => model == null
                    ? const SizedBox.shrink()
                    : ListenableBuilder(
                        listenable: model,
                        builder: (context, _) => Visibility(
                          visible: model.hasMachinePlate,
                          maintainSize: true,
                          maintainAnimation: true,
                          maintainState: true,
                          // 표기 규정상 다 보여야 해서 폭이 모자라면 글자를 줄인다(노트8에서 잘림, AC-43).
                          child: const FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'powered by Google Translate',
                              style: TextStyle(color: Color(0xD9FFFFFF), fontSize: 10.5),
                              maxLines: 1,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12), // 출처 글자와 원문 버튼 사이(QA L4)
            Listener(
              onPointerDown: (_) => onOrigDown(),
              onPointerUp: (_) => onOrigUp(),
              onPointerCancel: (_) => onOrigUp(),
              child: Semantics(
                button: true,
                toggled: original,
                label: l.camOriginal,
                excludeSemantics: true,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: original ? Colors.white : Colors.black54,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: const Color(0x99FFFFFF), width: 1.5),
                  ),
                  child: Text(
                    l.camOriginal,
                    style: TextStyle(
                      color: original ? const Color(0xFF0B1220) : Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            const Expanded(child: SizedBox()),
          ]),
        ]),
      ),
    );
  }
}

/// 번역 모델이 없을 때 위쪽 배너(FR-MT-02·03). 받는 동안에도 카메라와 사전 판은 계속 동작한다.
class _ModelBanner extends StatelessWidget {
  const _ModelBanner({required this.session});

  final CameraSession session;

  Future<void> _download(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await session.downloadModel();
    final ok = session.modelState.value == ModelState.ready;
    messenger.showSnackBar(SnackBar(content: Text(ok ? l.camDlDone : l.camDlFailed)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.tokens;
    return ValueListenableBuilder(
      valueListenable: session.modelState,
      builder: (context, state, _) {
        if (state == null || state == ModelState.ready) return const SizedBox.shrink();
        final busy = state == ModelState.downloading;
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: DecoratedBox(
            decoration: BoxDecoration(color: t.paper, borderRadius: BorderRadius.circular(14), boxShadow: paperShadowSm),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Text(l.camDlTitle(translationModelMb), style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: t.ink)),
                    const SizedBox(height: 2),
                    Text(l.camDlBody, style: TextStyle(fontSize: 12.5, color: t.inkSoft)),
                  ]),
                ),
                const SizedBox(width: 8),
                busy
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2, color: t.navy)),
                          const SizedBox(width: 8),
                          Text(l.camDlBusy, style: TextStyle(fontSize: 13, color: t.inkSoft)),
                        ]),
                      )
                    : FilledButton(
                        onPressed: () => _download(context),
                        style: FilledButton.styleFrom(backgroundColor: t.cta, foregroundColor: t.ctaInk, shape: const StadiumBorder()),
                        child: Text(l.camDlBtn, style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
              ]),
            ),
          ),
        );
      },
    );
  }
}

/// 권한 설명(FR-CAM-01). 거부 뒤에는 설정으로 가는 버튼을 앞에 둔다(AC-13).
class _PermissionView extends StatelessWidget {
  const _PermissionView({required this.session});

  final CameraSession session;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final permanent = session.permissionStatus == CameraPermissionStatus.permanentlyDenied;
    final denied = permanent || session.deniedThisRun;
    final busy = session.phase == CameraPhase.requesting;
    return _Notice(
      title: denied ? l.camPermDeniedTitle : l.camPermTitle,
      body: denied ? l.camPermDeniedBody : l.camPermBody,
      primary: permanent
          ? (l.camOpenSettings, session.openSettings)
          : (l.camAllow, busy ? null : session.requestPermission),
      secondary: denied && !permanent ? (l.camOpenSettings, session.openSettings) : null,
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.session});

  final CameraSession session;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _Notice(title: l.camErrorTitle, body: l.camErrorBody, primary: (l.camRetry, session.retry));
  }
}

/// 배경 위 종이 한 장: 카메라 그림, 제목, 설명, 버튼.
class _Notice extends StatelessWidget {
  const _Notice({required this.title, required this.body, required this.primary, this.secondary});

  final String title;
  final String body;
  final (String, VoidCallback?) primary;
  final (String, VoidCallback?)? secondary;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GroundBackground(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: DecoratedBox(
              decoration: BoxDecoration(color: t.paper, borderRadius: BorderRadius.circular(18), boxShadow: paperShadowSm),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 20),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(color: t.paperAlt, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: GIcon(GIcons.camera, size: 30, color: t.navy),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(title,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: t.ink)),
                  const SizedBox(height: 10),
                  Text(body, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, height: 1.45, color: t.inkSoft)),
                  const SizedBox(height: 22),
                  FilledButton(
                    onPressed: primary.$2,
                    style: FilledButton.styleFrom(
                      backgroundColor: t.cta,
                      foregroundColor: t.ctaInk,
                      shape: const StadiumBorder(),
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: Text(primary.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  ),
                  if (secondary case (final label, final onTap)) ...[
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: onTap,
                      style: TextButton.styleFrom(foregroundColor: t.navy, minimumSize: const Size.fromHeight(46)),
                      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    ),
                  ],
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 프로토타입 .toggle: 흰 알약 + 스위치(켜면 강조색).
class _QuizToggle extends StatelessWidget {
  const _QuizToggle({required this.on, required this.label, required this.onTap});

  final bool on;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      toggled: on,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        key: const ValueKey('cam-quiz'),
        onTap: onTap,
        child: Container(
          height: 40,
          padding: const EdgeInsets.only(left: 14, right: 6),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(label.toUpperCase(), style: GFonts.label(const Color(0xFF14213D), size: 11)),
            const SizedBox(width: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 34,
              height: 20,
              padding: const EdgeInsets.all(3),
              alignment: on ? Alignment.centerRight : Alignment.centerLeft,
              decoration: BoxDecoration(color: on ? t.accent : const Color(0xFFCBD2E1), borderRadius: BorderRadius.circular(10)),
              child: Container(width: 14, height: 14, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
            ),
          ]),
        ),
      ),
    );
  }
}
