import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../l10n/app_localizations.dart';
import '../common/ganpan_icons.dart';
import '../common/paper.dart';
import '../common/tokens.dart';
import '../providers.dart';
import 'camera_session.dart';

/// Camera 탭(설계서 7.4). D26: 권한 설명·거부 처리, 프리뷰, 생명주기. D27: 줄 단위 글자 인식(아직 화면에는 안 그림).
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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: ListenableBuilder(
          listenable: _session,
          builder: (context, _) => switch (_session.phase) {
            CameraPhase.running => _Running(session: _session),
            CameraPhase.permissionNeeded || CameraPhase.requesting => _PermissionView(session: _session),
            CameraPhase.error => _ErrorView(session: _session),
            CameraPhase.off || CameraPhase.checking || CameraPhase.initializing => const SizedBox.expand(),
          },
        ),
      ),
    );
  }
}

class _Running extends StatelessWidget {
  const _Running({required this.session});

  final CameraSession session;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Stack(fit: StackFit.expand, children: [
      session.feed!.preview(),
      if (kDebugMode) _DebugLineBoxes(session: session),
      Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: DecoratedBox(
            decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              child: Text(l.camAim, style: const TextStyle(color: Colors.white, fontSize: 14)),
            ),
          ),
        ),
      ),
    ]);
  }
}

/// 디버그 빌드 전용: 추적 중인 줄 테두리(안정 전 하늘색, 안정 뒤 초록색, 사전에 맞으면 노란색). 판 그리기(PlateLayer)가 생기면 뺀다.
class _DebugLineBoxes extends StatelessWidget {
  const _DebugLineBoxes({required this.session});

  final CameraSession session;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ValueListenableBuilder(
          valueListenable: session.tracks,
          builder: (context, tracks, _) {
            final image = session.lastResult.value?.imageSize;
            return CustomPaint(
              key: const ValueKey('ocr-debug-boxes'),
              painter: image == null ? null : _TrackBoxPainter(tracks, image, session.resolutions.value),
              size: Size.infinite,
            );
          },
        ),
      );
}

class _TrackBoxPainter extends CustomPainter {
  _TrackBoxPainter(this.tracks, this.image, this.resolutions);

  final List<TrackedLine> tracks;
  final ImageSize image;
  final Map<int, Resolution?> resolutions;

  @override
  void paint(Canvas canvas, Size size) {
    final m = ViewMapping.cover(image, size.width, size.height);
    for (final t in tracks) {
      final hit = resolutions[t.id];
      final color = hit != null
          ? const Color(0xFFFFD600)
          : t.stable
              ? const Color(0xFF00E676)
              : const Color(0xFF00E5FF);
      final pts = [for (final (x, y) in m.mapQuad(t.quad)) Offset(x, y)];
      canvas.drawPath(
        Path()..addPolygon(pts, true),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = t.stable ? 3 : 1.5
          ..color = color,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: '#${t.id} ${t.text}${hit == null ? '' : ' → ${hit.entry.id}'}',
          style: TextStyle(color: color, fontSize: 11),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: size.width);
      tp.paint(canvas, pts.first - Offset(0, tp.height + 1));
    }
  }

  @override
  bool shouldRepaint(_TrackBoxPainter old) => true;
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
