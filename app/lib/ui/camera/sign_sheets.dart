import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../l10n/app_localizations.dart';
import '../common/ganpan_icons.dart';
import '../common/pack_image.dart';
import '../common/tokens.dart';
import '../common/typography.dart';
import '../learn/learn_controller.dart';
import '../learn/widgets/card_faces.dart';
import '../providers.dart';

/// 판을 탭하면 여는 시트(설계서 7.4, PRD FR-OVERLAY-06). 학습 간판 → 상세, 기계 번역 → 간단.
/// 비슷한 간판을 누르면 같은 시트 안에서 그 항목의 상세로 바뀌고 Back으로 돌아온다(FR-SIMILAR-04).
Future<void> showSignSheet(BuildContext context, SheetPage first, {required String lang}) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FractionallySizedBox(heightFactor: 0.82, child: SignSheet(first: first, lang: lang)),
    );

/// 시트 한 장의 내용.
sealed class SheetPage {
  const SheetPage();
}

/// 학습 간판 상세. [raw]는 카메라가 읽은 줄(비슷한 간판에서 왔으면 키워드), [match]·[translation]은 비슷한 간판 계산용.
final class DetailPage extends SheetPage {
  const DetailPage({required this.entryId, required this.raw, this.match, this.translation});

  final String entryId;
  final String raw;
  final MatchResult? match;
  final String? translation;
}

/// 사전에 없는 줄의 기계 번역.
final class MachinePage extends SheetPage {
  const MachinePage({required this.raw, required this.translation});

  final String raw;
  final String translation;
}

class SignSheet extends StatefulWidget {
  const SignSheet({super.key, required this.first, required this.lang});

  final SheetPage first;
  final String lang;

  @override
  State<SignSheet> createState() => _SignSheetState();
}

class _SignSheetState extends State<SignSheet> {
  late final _stack = <SheetPage>[widget.first];

  void _push(SimilarItem item) => setState(() => _stack.add(DetailPage(
        entryId: item.entry.id,
        raw: item.entry.keyword,
        match: MatchResult(
          entry: item.entry,
          kind: MatchKind.exact,
          matchedText: item.entry.keyword,
          span: (0, item.entry.keyword.length),
        ),
      )));

  @override
  Widget build(BuildContext context) {
    final page = _stack.last;
    final back = _stack.length > 1 ? () => setState(_stack.removeLast) : null;
    final similar = switch (page) {
      DetailPage(:final match, :final raw, :final translation) =>
        _SimilarList(key: ValueKey(_stack.length), match: match, raw: raw, translation: translation, lang: widget.lang, onTap: _push),
      MachinePage(:final raw, :final translation) =>
        _SimilarList(key: ValueKey(_stack.length), raw: raw, translation: translation, lang: widget.lang, onTap: _push),
    };
    return _SheetFrame(
      onBack: back,
      child: switch (page) {
        DetailPage(:final entryId, :final raw) => SignDetailSheet(entryId: entryId, raw: raw, similar: similar),
        MachinePage(:final raw, :final translation) => MachineSheet(raw: raw, translation: translation, similar: similar),
      },
    );
  }
}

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
  const _SheetFrame({required this.child, this.onBack});

  final Widget child;
  final VoidCallback? onBack;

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
        if (onBack != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onBack,
              style: TextButton.styleFrom(foregroundColor: t.navy),
              icon: const Icon(Icons.arrow_back, size: 18),
              label: Text(AppLocalizations.of(context).back, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        Expanded(child: child),
      ]),
    );
  }
}

/// 학습 간판 상세: 원문 → 키워드, 뒷면 정보(발음·문장·🔊), ☆. "+ Add to deck"·비슷한 간판은 다음 단계.
class SignDetailSheet extends ConsumerWidget {
  const SignDetailSheet({super.key, required this.entryId, required this.raw, this.similar});

  final String entryId;

  /// 카메라가 읽은 줄 글자.
  final String raw;
  final Widget? similar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final view = ref.watch(cardViewProvider(entryId)).value;
    if (view == null) return const SizedBox.shrink();
    final e = view.entry;
    final readAs = Normalizer.brandKey(raw) != Normalizer.brandKey(e.keyword);
    SpeechRequest req(SpeechKind k) =>
        SpeechRequest(text: k == SpeechKind.keyword ? (e.speechText ?? e.keyword) : e.sentenceKo, kind: k, entryId: e.id);
    return Padding(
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
          ?similar,
        ]),
    );
  }
}

/// 사전에 없는 줄: 원문, 기계 번역과 출처 표기(FR-MT-05·07), 🔊(기기 음성), "Not in our dictionary yet",
/// "Save for later"(저장은 M3에서, 지금은 안내만).
class MachineSheet extends ConsumerWidget {
  const MachineSheet({super.key, required this.raw, required this.translation, this.similar});

  final String raw;
  final String translation;
  final Widget? similar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    return ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 20), children: [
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
        ?similar,
      ]);
  }
}

/// "Similar signs" 가로 목록(최대 6, 썸네일 72dp·키워드·label). 결과가 없으면 영역을 숨긴다(FR-SIMILAR-01).
class _SimilarList extends ConsumerStatefulWidget {
  const _SimilarList({
    super.key,
    this.match,
    required this.raw,
    required this.translation,
    required this.lang,
    required this.onTap,
  });

  final MatchResult? match;
  final String raw;
  final String? translation;
  final String lang;
  final void Function(SimilarItem) onTap;

  @override
  ConsumerState<_SimilarList> createState() => _SimilarListState();
}

class _SimilarListState extends ConsumerState<_SimilarList> {
  late final Future<List<(SimilarItem, ImageAsset?)>> _items = _load();

  Future<List<(SimilarItem, ImageAsset?)>> _load() async {
    final items = await ref.read(findSimilarSignsProvider)(
      match: widget.match,
      raw: widget.raw,
      translation: widget.translation,
      lang: widget.lang,
    );
    final dict = ref.read(dictionaryProvider);
    return [for (final i in items) (i, i.imageId == null ? null : await dict.image(i.imageId!))];
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final tag = Localizations.localeOf(context).toLanguageTag();
    return FutureBuilder(
      future: _items,
      builder: (context, snap) {
        final items = snap.data ?? const [];
        if (items.isEmpty) return const SizedBox.shrink();
        return Column(key: const ValueKey('similar'), crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 14),
          Text(l.similar.toUpperCase(), style: GFonts.label(t.inkSoft, size: 11)),
          const SizedBox(height: 8),
          SizedBox(
            height: 118,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final (item, img) = items[i];
                return GestureDetector(
                  key: ValueKey('similar-${item.entry.id}-${item.imageId}'),
                  onTap: () => widget.onTap(item),
                  child: SizedBox(
                    width: 72,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 72,
                          height: 72,
                          color: t.paper,
                          alignment: Alignment.center,
                          child: img == null
                              ? Text(item.entry.keyword, style: GFonts.korean(size: 16, color: t.ink), textAlign: TextAlign.center)
                              : Image(image: packImage(img.path), width: 72, height: 72, fit: BoxFit.cover),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(item.entry.keyword,
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: GFonts.korean(size: 13, color: t.ink)),
                      Text(item.entry.translationFor(tag).label,
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: t.inkSoft)),
                    ]),
                  ),
                );
              },
            ),
          ),
        ]);
      },
    );
  }
}
