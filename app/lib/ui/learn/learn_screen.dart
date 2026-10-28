import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../l10n/app_localizations.dart';
import '../common/ganpan_icons.dart';
import '../common/paper.dart';
import '../common/tokens.dart';
import '../common/typography.dart';
import '../providers.dart';
import '../route/arrival_view.dart';
import '../route/route_map_view.dart';
import '../route/stop_view.dart';
import 'learn_controller.dart';
import 'scope_sheet.dart';
import 'widgets/card_faces.dart';
import 'widgets/round_ticket.dart';
import 'widgets/swipe_card_stack.dart';

/// 회차 화면(앱 시작 화면, 설계서 7.2).
class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key});

  @override
  ConsumerState<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends ConsumerState<LearnScreen> {
  final _swipe = SwipeCardController();
  late final SpeakText _speaker;

  @override
  void initState() {
    super.initState();
    _speaker = ref.read(speakTextProvider);
  }

  @override
  void dispose() {
    _speaker.stop(); // 학습 화면을 떠나면 멈춘다(FR-VOICE-09)
    super.dispose();
  }

  Future<void> _speak(String entryId, SpeechKind kind) async {
    final view = ref.read(cardViewProvider(entryId)).value;
    if (view == null) return;
    final e = view.entry;
    final text = kind == SpeechKind.keyword ? (e.speechText ?? e.keyword) : e.sentenceKo;
    final r = await _speaker(SpeechRequest(text: text, kind: kind, entryId: entryId));
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    final msg = switch (r) {
      Played(firstDeviceFallback: true) => l.deviceVoiceShort,
      Unavailable() => l.noKoreanVoice,
      _ => null,
    };
    if (msg != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 2)));
    }
  }

  void _onFace(String entryId, CardFace face) {
    final auto = ref.read(settingsProvider).value?.autoPlay ?? false;
    if (face.side == Side.back && auto) _speak(entryId, SpeechKind.keyword);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(learnControllerProvider);
    return Scaffold(
      body: GroundBackground(
        skyline: async.value?.view == LearnView.session,
        child: SafeArea(
          bottom: false,
          child: async.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (s) => _body(context, s),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, LearnState s) {
    final controller = ref.read(learnControllerProvider.notifier);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: switch (s.view) {
        LearnView.session => KeyedSubtree(key: const ValueKey('session'), child: _session(context, s)),
        LearnView.arrive => ArrivalView(
            key: const ValueKey('arrive'),
            roundNo: s.round!.no,
            result: s.arrival!,
            onRetry: controller.retry,
            onNext: controller.nextFlight,
          ),
        LearnView.route => KeyedSubtree(key: const ValueKey('route'), child: _route(context, s)),
      },
    );
  }

  Widget _route(BuildContext context, LearnState s) {
    final controller = ref.read(learnControllerProvider.notifier);
    final map = ref.watch(routeMapProvider(s.routeVersion)).value;
    final hasNext = ref.watch(hasNextRoundProvider(s.routeVersion)).value ?? false;
    final empty = ref.watch(emptyScopeProvider(s.routeVersion)).value;
    final catalog = ref.watch(categoriesProvider).value;
    if (map == null) return const SizedBox.expand();
    return RouteMapView(
      map: map,
      flyFrom: s.flyFrom,
      hasNextRound: hasNext,
      onFly: controller.fly,
      onPick: (id) async {
        final ok = await controller.chooseStop(id);
        if (!ok && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).finishFirst)));
        }
      },
      onLanded: controller.landed,
      onScope: () => showScopeSheet(context, ref),
      emptyScope: empty == null || catalog == null ? null : scopeLabel(AppLocalizations.of(context), empty, catalog, Localizations.localeOf(context).toLanguageTag()),
      onStudyAll: controller.studyAll,
    );
  }

  Widget _session(BuildContext context, LearnState s) {
    final round = s.round!;
    final controller = ref.read(learnControllerProvider.notifier);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(children: [
        Consumer(builder: (context, ref, _) {
          final stop = ref.watch(stopViewProvider(round.stopId)).value;
          final tag = Localizations.localeOf(context).toLanguageTag();
          return RoundTicket(
            roundNo: round.no,
            total: s.total,
            done: s.doneCount,
            destination: stop?.stop.nameFor(tag),
            destinationKo: stop?.stop.name['ko'],
            illustration: stop?.svg,
            onRoute: controller.openRoute,
            onScope: () => showScopeSheet(context, ref),
          );
        }),
        const SizedBox(height: 30),
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 452),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 22),
                child: s.displayedId == null
                    ? const SizedBox.expand()
                    : SwipeCardStack(
                        cardKey: s.cardKey,
                        entryId: s.displayedId!,
                        behindIds: s.behindIds,
                        initialFace: s.face,
                        controller: _swipe,
                        builder: (context, id, side) => _CardFace(
                          id: id,
                          side: side,
                          visaNo: s.doneCount + 1,
                          onSpeak: (kind) => _speak(id, kind),
                        ),
                        stampBuilder: (context, stamp) => _Stamp(stamp),
                        onGrade: controller.grade,
                        onFaceChanged: (face) => _onFace(s.displayedId!, face),
                        onDismissed: (_) {
                          _speaker.stop();
                          controller.dismissed();
                        },
                      ),
              ),
            ),
          ),
        ),
        _Controls(
          canUndo: s.canUndo,
          onAgain: _swipe.tapAgain,
          onUndo: controller.undo,
          onGood: _swipe.tapGood,
        ),
      ]),
    );
  }
}

class _CardFace extends ConsumerWidget {
  const _CardFace({required this.id, required this.side, required this.visaNo, required this.onSpeak});

  final String id;
  final Side side;
  final int visaNo;
  final void Function(SpeechKind kind) onSpeak;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(cardViewProvider(id)).value;
    if (view == null) {
      return DecoratedBox(
        decoration: BoxDecoration(color: context.tokens.paper, borderRadius: BorderRadius.circular(20)),
      );
    }
    void star() => toggleFavorite(ref, id);
    return side == Side.front
        ? PostcardFront(view: view, onStar: star)
        : VisaBack(
            view: view,
            visaNo: visaNo,
            onStar: star,
            onSpeakKeyword: () => onSpeak(SpeechKind.keyword),
            onSpeakSentence: () => onSpeak(SpeechKind.sentence),
          );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp(this.stamp);

  final Stamp stamp;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final (text, color) = switch (stamp) {
      Stamp.gotIt => ('${l.stampGot} ✓', t.good),
      Stamp.again => ('${l.stampAgain} ✕', t.accent),
      Stamp.next => ('${l.stampNext} →', const Color(0xFF13284B)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xEBFFFFFF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color, width: 4),
      ),
      child: Text(text, style: GFonts.label(color, size: 22).copyWith(letterSpacing: 2.2)),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.canUndo, required this.onAgain, required this.onUndo, required this.onGood});

  final bool canUndo;
  final VoidCallback onAgain;
  final VoidCallback onUndo;
  final VoidCallback onGood;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    const label = TextStyle(fontWeight: FontWeight.w700, fontSize: 16);
    return SizedBox(
      height: 54,
      child: Row(children: [
        Expanded(
          child: OutlinedButton(
            onPressed: onAgain,
            style: OutlinedButton.styleFrom(
              backgroundColor: t.againBg,
              foregroundColor: t.gInk,
              side: BorderSide(color: t.gInk, width: 2),
              shape: const StadiumBorder(),
              minimumSize: const Size.fromHeight(54),
            ),
            child: Text(l.againBtn, style: label),
          ),
        ),
        const SizedBox(width: 10),
        Semantics(
          button: true,
          enabled: canUndo,
          label: l.undo,
          child: Opacity(
            opacity: canUndo ? 1 : .35,
            child: Material(
              color: t.undoBg,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: canUndo ? onUndo : null,
                child: SizedBox.square(dimension: 54, child: Center(child: GIcon(GIcons.undo, size: 20, color: t.gInk))),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton(
            onPressed: onGood,
            style: FilledButton.styleFrom(
              backgroundColor: t.cta,
              foregroundColor: t.ctaInk,
              shape: const StadiumBorder(),
              minimumSize: const Size.fromHeight(54),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Flexible(child: Text(l.gotBtn, style: label, overflow: TextOverflow.fade, softWrap: false)),
              const SizedBox(width: 8),
              RotatedBox(quarterTurns: 1, child: GIcon(GIcons.plane, size: 16, color: t.ctaInk)),
            ]),
          ),
        ),
      ]),
    );
  }
}
