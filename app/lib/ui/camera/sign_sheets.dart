import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../l10n/app_localizations.dart';
import '../common/ganpan_icons.dart';
import '../common/tokens.dart';
import '../common/typography.dart';
import '../learn/learn_controller.dart';
import '../learn/widgets/card_faces.dart';
import '../providers.dart';

/// 판을 탭하면 여는 시트(설계서 7.4, PRD FR-OVERLAY-06). 학습 간판 → [SignDetailSheet], 기계 번역 → [MachineSheet].
Future<void> showSignSheet(BuildContext context, Widget sheet) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FractionallySizedBox(heightFactor: 0.82, child: sheet),
    );

/// 화면에서 읽은 원문을 소리 내 읽는다(사전 항목이면 팩 음성부터).
Future<void> _speak(WidgetRef ref, BuildContext context, SpeechRequest req) async {
  final r = await ref.read(speakTextProvider)(req);
  if (!context.mounted) return;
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

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(color: t.paperAlt, borderRadius: const BorderRadius.vertical(top: Radius.circular(22))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(
          child: Container(
            margin: const EdgeInsets.only(top: 10, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: t.line, borderRadius: BorderRadius.circular(2)),
          ),
        ),
        Expanded(child: child),
      ]),
    );
  }
}

/// 학습 간판 상세: 원문 → 키워드, 뒷면 정보(발음·문장·🔊), ☆. "+ Add to deck"·비슷한 간판은 다음 단계.
class SignDetailSheet extends ConsumerWidget {
  const SignDetailSheet({super.key, required this.entryId, required this.raw});

  final String entryId;

  /// 카메라가 읽은 줄 글자.
  final String raw;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final view = ref.watch(cardViewProvider(entryId)).value;
    if (view == null) return const _SheetFrame(child: SizedBox.shrink());
    final e = view.entry;
    final readAs = Normalizer.brandKey(raw) != Normalizer.brandKey(e.keyword);
    SpeechRequest req(SpeechKind k) =>
        SpeechRequest(text: k == SpeechKind.keyword ? (e.speechText ?? e.keyword) : e.sentenceKo, kind: k, entryId: e.id);
    return _SheetFrame(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (readAs)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text.rich(
                key: const ValueKey('read-as'),
                TextSpan(style: TextStyle(fontSize: 14, color: t.inkSoft), children: [
                  TextSpan(text: '${l.readAs}: '),
                  TextSpan(text: raw, style: TextStyle(fontWeight: FontWeight.w700, color: t.ink, locale: GFonts.ko)),
                  const TextSpan(text: ' → '),
                  TextSpan(text: e.keyword, style: TextStyle(fontWeight: FontWeight.w700, color: t.ink, locale: GFonts.ko)),
                ]),
              ),
            ),
          Expanded(
            child: VisaBack(
              view: view,
              visaNo: null,
              onStar: () => toggleFavorite(ref, entryId),
              onSpeakKeyword: () => _speak(ref, context, req(SpeechKind.keyword)),
              onSpeakSentence: () => _speak(ref, context, req(SpeechKind.sentence)),
            ),
          ),
        ]),
      ),
    );
  }
}

/// 사전에 없는 줄: 원문, 기계 번역과 출처 표기(FR-MT-05·07), 🔊(기기 음성), "Not in our dictionary yet",
/// "Save for later"(저장은 M3에서, 지금은 안내만).
class MachineSheet extends ConsumerWidget {
  const MachineSheet({super.key, required this.raw, required this.translation});

  final String raw;
  final String translation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    return _SheetFrame(
      child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 20), children: [
        Row(children: [
          Expanded(child: Text(raw, style: GFonts.korean(size: 28, color: t.ink))),
          IconButton(
            tooltip: l.playPronunciation,
            onPressed: () => _speak(ref, context, SpeechRequest(text: raw, kind: SpeechKind.raw)),
            icon: GIcon(GIcons.speaker, size: 22, color: t.navy),
          ),
        ]),
        const SizedBox(height: 10),
        Text(translation, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: t.ink)),
        const SizedBox(height: 4),
        Text('${l.mtLabel} · powered by Google Translate', style: TextStyle(fontSize: 12, color: t.inkSoft)),
        const SizedBox(height: 18),
        Text.rich(TextSpan(style: TextStyle(fontSize: 14, height: 1.45, color: t.inkSoft), children: [
          TextSpan(text: '${l.notIn}. ', style: TextStyle(fontWeight: FontWeight.w700, color: t.ink)),
          TextSpan(text: l.unknownDesc),
        ])),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: () => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l.saveLaterSoon))),
          style: FilledButton.styleFrom(
            backgroundColor: t.cta,
            foregroundColor: t.ctaInk,
            shape: const StadiumBorder(),
            minimumSize: const Size.fromHeight(50),
          ),
          child: Text(l.saveLater, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        ),
      ]),
    );
  }
}
