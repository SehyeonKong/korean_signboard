import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../l10n/app_localizations.dart';
import '../common/ganpan_icons.dart';
import '../common/pack_image.dart';
import '../common/sign_photo.dart';
import '../common/tokens.dart';
import '../common/typography.dart';
import '../deck/deck_data.dart';
import '../deck/undo_delete.dart';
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
/// [photo]는 판을 탭한 순간 잘라 둔 사진(비슷한 간판에서 왔으면 없음).
final class DetailPage extends SheetPage {
  const DetailPage({required this.entryId, required this.raw, this.match, this.translation, this.photo});

  final String entryId;
  final String raw;
  final MatchResult? match;
  final String? translation;
  final Future<CroppedPhoto?>? photo;
}

/// 사전에 없는 줄의 기계 번역.
final class MachinePage extends SheetPage {
  const MachinePage({required this.raw, required this.translation, this.photo});

  final String raw;
  final String translation;
  final Future<CroppedPhoto?>? photo;
}

/// 덱의 카드 상세(설계서 7.5): 사진 목록(사용자 사진은 지울 수 있음), 뒷면 정보, ☆, 덱에서 빼기·되돌리기,
/// 비슷한 간판(FR-SIMILAR-05).
final class DeckCardPage extends SheetPage {
  const DeckCardPage({required this.entryId});

  final String entryId;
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

  void _push(SimilarItem item) => setState(() => _stack.add(_stack.last is DeckCardPage
      ? DeckCardPage(entryId: item.entry.id)
      : DetailPage(entryId: item.entry.id, raw: item.entry.keyword, match: _exact(item.entry))));

  @override
  Widget build(BuildContext context) {
    final page = _stack.last;
    final back = _stack.length > 1 ? () => setState(_stack.removeLast) : null;
    final similar = switch (page) {
      DeckCardPage(:final entryId) => _DeckSimilar(key: ValueKey(_stack.length), entryId: entryId, lang: widget.lang, onTap: _push),
      DetailPage(:final match, :final raw, :final translation) =>
        _SimilarList(key: ValueKey(_stack.length), match: match, raw: raw, translation: translation, lang: widget.lang, onTap: _push),
      MachinePage(:final raw, :final translation) =>
        _SimilarList(key: ValueKey(_stack.length), raw: raw, translation: translation, lang: widget.lang, onTap: _push),
    };
    return _SheetFrame(
      onBack: back,
      child: switch (page) {
        DetailPage(:final entryId, :final raw, :final photo) =>
          SignDetailSheet(entryId: entryId, raw: raw, photo: photo, similar: similar),
        MachinePage(:final raw, :final translation, :final photo) =>
          MachineSheet(raw: raw, translation: translation, lang: widget.lang, photo: photo, similar: similar),
        DeckCardPage(:final entryId) => DeckCardSheet(entryId: entryId, similar: similar),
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

/// 학습 간판 상세: 원문 → 키워드, 뒷면 정보(발음·문장·🔊), ☆, "+ Add to deck"(FR-DECK-03·04), 비슷한 간판.
class SignDetailSheet extends ConsumerWidget {
  const SignDetailSheet({super.key, required this.entryId, required this.raw, this.photo, this.similar});

  final String entryId;

  /// 카메라가 읽은 줄 글자.
  final String raw;
  final Future<CroppedPhoto?>? photo;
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
    // 시트 전체를 한 번에 스크롤한다(카드를 고정 높이로 자르지 않게, QA M7).
    return SingleChildScrollView(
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
          VisaBack(
            view: view,
            visaNo: null,
            fill: false,
            onStar: () => toggleFavorite(ref, entryId),
            onSpeakKeyword: () => _speak(ref, context, req(SpeechKind.keyword)),
            onSpeakSentence: () => _speak(ref, context, req(SpeechKind.sentence)),
          ),
          const SizedBox(height: 12),
          AddToDeckButton(entryId: entryId, photo: photo),
          ?similar,
        ]),
    );
  }
}

/// 사전에 없는 줄: 원문, 기계 번역과 출처 표기(FR-MT-05·07), 🔊(기기 음성), "Not in our dictionary yet",
/// "Save for later"(FR-DECK-07: 원문·그때 기계 번역·사진을 Unknown에 저장).
class MachineSheet extends ConsumerWidget {
  const MachineSheet(
      {super.key, required this.raw, required this.translation, required this.lang, this.photo, this.similar});

  final String raw;
  final String translation;
  final String lang;
  final Future<CroppedPhoto?>? photo;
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
        _BusyButton(
          key: const ValueKey('save-later'),
          label: l.saveLater,
          doneLabel: l.savedDone,
          onPressed: () async {
            final shot = await photo;
            final (sign: _, :result) = await ref.read(saveUnknownSignProvider)(raw,
                machineTranslation: translation, mtLocale: lang, jpeg: shot?.jpeg);
            ref.invalidate(deckDataProvider);
            if (shot != null) await ref.read(enforceBackupBudgetProvider)();
            return result == SaveResult.alreadySaved ? l.alreadySaved : l.savedForLater;
          },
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
                              // 키워드 상자를 중심으로 자른다(QA L3)
                              : SignPhoto(image: packImage(img.path), box: img.keywordBox, showBox: false),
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

/// 덱 추가 버튼. My Street에 이미 있으면 "In deck ✓ · Add photo"(사진만 붙임, FR-DECK-04).
class AddToDeckButton extends ConsumerWidget {
  const AddToDeckButton({super.key, required this.entryId, this.photo, this.fromQuizWrong = false, this.label});

  final String entryId;
  final Future<CroppedPhoto?>? photo;

  /// 퀴즈에서 틀린 뒤 추가 → 다음 회차 맨 앞(FR-QUIZ-04).
  final bool fromQuizWrong;

  /// 기본 문구 대신(퀴즈 오답 "Study first").
  final String? label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final card = ref.watch(studyCardProvider(entryId)).value;
    final inStreet = card != null && card.streetAddedAt != null && card.inDeck;
    return _BusyButton(
      key: const ValueKey('add-to-deck'),
      label: inStreet ? l.inDeckAddPhoto : (label ?? l.addToDeck),
      secondary: inStreet,
      onPressed: () async {
        final shot = await photo;
        final r = await ref
            .read(addSignToDeckProvider)(entryId, jpeg: shot?.jpeg, keywordBox: shot?.keywordBox, fromQuizWrong: fromQuizWrong);
        ref
          ..invalidate(studyCardProvider(entryId))
          ..invalidate(cardViewProvider(entryId))
          ..invalidate(deckDataProvider);
        if (shot != null) await ref.read(enforceBackupBudgetProvider)();
        if (r != AddResult.alreadyInDeck) await ref.read(studyRepositoryProvider).bumpCounter(StatCounters.cameraAdded);
        return switch (r) {
          AddResult.added => l.addedToStreet,
          AddResult.photoAdded => l.photoAdded,
          AddResult.alreadyInDeck => l.alreadyInDeck,
        };
      },
    );
  }
}

/// 누르면 일을 하는 동안 막고, 끝나면 돌려받은 문구를 토스트로 띄우는 버튼.
class _BusyButton extends StatefulWidget {
  const _BusyButton({super.key, required this.label, required this.onPressed, this.secondary = false, this.doneLabel});

  final String label;
  final Future<String> Function() onPressed;
  final bool secondary;

  /// 있으면 한 번 성공한 뒤 이 글자로 바뀌고 꺼진다(다시 눌러 "이미 저장" 안내를 받지 않게, QA L2).
  final String? doneLabel;

  @override
  State<_BusyButton> createState() => _BusyButtonState();
}

class _BusyButtonState extends State<_BusyButton> {
  var _busy = false;
  var _done = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).saveFailed;
    String msg;
    var ok = false;
    try {
      msg = await widget.onPressed();
      ok = true;
    } catch (_) {
      msg = failed;
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _done = ok && widget.doneLabel != null;
      });
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 2)));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final child = _busy
        ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.4))
        : Text(_done ? widget.doneLabel! : widget.label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16));
    final onPressed = _busy || _done ? null : _run;
    final shape = FilledButton.styleFrom(shape: const StadiumBorder(), minimumSize: const Size.fromHeight(50));
    return widget.secondary
        ? OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: t.navy,
              side: BorderSide(color: t.navy, width: 1.5),
              shape: const StadiumBorder(),
              minimumSize: const Size.fromHeight(50),
            ),
            child: child,
          )
        : FilledButton(
            onPressed: onPressed,
            style: shape.copyWith(
              backgroundColor: WidgetStatePropertyAll(t.cta),
              foregroundColor: WidgetStatePropertyAll(t.ctaInk),
            ),
            child: child,
          );
  }
}

MatchResult _exact(SignEntry e) =>
    MatchResult(entry: e, kind: MatchKind.exact, matchedText: e.keyword, span: (0, e.keyword.length));

/// 덱 카드의 비슷한 간판: 그 항목 자신을 키워드로 찾는다(자기 자신은 빠진다).
class _DeckSimilar extends ConsumerWidget {
  const _DeckSimilar({super.key, required this.entryId, required this.lang, required this.onTap});

  final String entryId;
  final String lang;
  final void Function(SimilarItem) onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = ref.watch(cardViewProvider(entryId)).value?.entry;
    if (e == null) return const SizedBox.shrink();
    return _SimilarList(
      key: ValueKey('deck-similar-$entryId'),
      match: _exact(e),
      raw: e.keyword,
      translation: e.translationFor('en').label,
      lang: lang,
      onTap: onTap,
    );
  }
}

/// 덱 카드 상세(설계서 7.5).
class DeckCardSheet extends ConsumerWidget {
  const DeckCardSheet({super.key, required this.entryId, this.similar});

  final String entryId;
  final Widget? similar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final view = ref.watch(cardViewProvider(entryId)).value;
    final item = ref.watch(deckDataProvider).value?.byId(entryId);
    if (view == null) return const SizedBox.shrink();
    final e = view.entry;
    final inDeck = item?.card.inDeck ?? true;
    SpeechRequest req(SpeechKind k) =>
        SpeechRequest(text: k == SpeechKind.keyword ? (e.speechText ?? e.keyword) : e.sentenceKo, kind: k, entryId: e.id);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (item != null && item.photos.length > 1) ...[
          _PhotoStrip(item: item),
          const SizedBox(height: 10),
        ],
        VisaBack(
          view: view,
          visaNo: null,
          fill: false,
          onStar: () async {
            await toggleFavorite(ref, entryId);
            ref.invalidate(deckDataProvider);
          },
          onSpeakKeyword: () => _speak(ref, context, req(SpeechKind.keyword)),
          onSpeakSentence: () => _speak(ref, context, req(SpeechKind.sentence)),
        ),
        const SizedBox(height: 12),
        _BusyButton(
          key: const ValueKey('deck-in-out'),
          label: inDeck ? l.removeDeck : l.restoreDeck,
          secondary: inDeck,
          onPressed: () async {
            await ref.read(setInDeckProvider)(entryId, inDeck: !inDeck);
            ref
              ..invalidate(deckDataProvider)
              ..invalidate(studyCardProvider(entryId));
            return inDeck ? l.removedDeck : l.restoredDeck;
          },
        ),
        ?similar,
      ]),
    );
  }
}

/// 카드에 붙은 사진 전부(사용자 사진 먼저). 사용자 사진은 ✕로 지운다.
class _PhotoStrip extends ConsumerWidget {
  const _PhotoStrip({required this.item});

  final DeckItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final store = ref.watch(imageStoreProvider);
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: item.photos.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final p = item.photos[i];
          final user = p.source == ImageSource.user;
          return Stack(children: [
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: const [BoxShadow(color: Color(0x4014213D), blurRadius: 8, offset: Offset(0, 3))],
              ),
              child: Image(
                key: ValueKey('photo-${p.id}'),
                image: photoImage(p, store),
                width: 112,
                height: 84,
                fit: BoxFit.cover,
                errorBuilder: (context, _, _) => SizedBox(width: 112, height: 84, child: ColoredBox(color: t.paperAlt)),
              ),
            ),
            if (user)
              Positioned(
                left: 6,
                bottom: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(color: t.accent, borderRadius: BorderRadius.circular(8)),
                  child: Text(l.yourPhoto, style: GFonts.label(Colors.white, size: 9)),
                ),
              ),
            if (user)
              Positioned(
                right: 2,
                top: 2,
                child: IconButton(
                  key: ValueKey('photo-delete-${p.id}'),
                  tooltip: l.deletePhoto,
                  visualDensity: VisualDensity.compact,
                  style: IconButton.styleFrom(backgroundColor: const Color(0x99000000)),
                  onPressed: () {
                    final container = ProviderScope.containerOf(context);
                    deleteWithUndo(context, p.id, () async {
                      await container.read(removeCardPhotoProvider)(item.entry.id, p.id);
                      container
                        ..invalidate(deckDataProvider)
                        ..invalidate(cardViewProvider(item.entry.id));
                    });
                  },
                  icon: const Icon(Icons.close, size: 16, color: Colors.white),
                ),
              ),
          ]);
        },
      ),
    );
  }
}
