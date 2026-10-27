import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../l10n/app_localizations.dart';
import '../common/ganpan_icons.dart';
import '../common/tokens.dart';
import '../common/typography.dart';
import '../providers.dart';
import 'sign_sheets.dart';

/// "?" 배지를 탭하면 여는 4지선다(설계서 7.4 퀴즈 시트, FR-QUIZ-02·03).
Future<void> showQuizSheet(BuildContext context,
        {required String entryId, required String raw, Future<CroppedPhoto?>? photo}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.82,
        child: QuizSheet(entryId: entryId, raw: raw, photo: photo),
      ),
    );

class QuizSheet extends ConsumerStatefulWidget {
  const QuizSheet({super.key, required this.entryId, required this.raw, this.photo});

  final String entryId;

  /// 카메라가 읽은 줄.
  final String raw;
  final Future<CroppedPhoto?>? photo;

  @override
  ConsumerState<QuizSheet> createState() => _QuizSheetState();
}

class _QuizSheetState extends ConsumerState<QuizSheet> {
  late final Future<(Quiz, Map<String, SignEntry>)?> _quiz = _load();
  int? _picked;
  bool? _correct;

  Future<(Quiz, Map<String, SignEntry>)?> _load() async {
    final tag = Localizations.localeOf(context).toLanguageTag();
    final quiz = await ref.read(buildQuizProvider)(widget.entryId, locale: tag);
    if (quiz == null) return null;
    final dict = ref.read(dictionaryProvider);
    return (quiz, {for (final id in quiz.optionIds) id: (await dict.byId(id))!});
  }

  Future<void> _answer(Quiz quiz, int i) async {
    if (_picked != null) return;
    setState(() => _picked = i);
    final ok = await ref.read(answerQuizProvider)(quiz, i);
    if (mounted) setState(() => _correct = ok);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final tag = Localizations.localeOf(context).toLanguageTag();
    return DecoratedBox(
      decoration: BoxDecoration(color: t.paperAlt, borderRadius: const BorderRadius.vertical(top: Radius.circular(22))),
      child: FutureBuilder(
        future: _quiz,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const SizedBox.expand();
          final data = snap.data;
          if (data == null) {
            return Center(child: Text(l.quizUnavailable, style: TextStyle(color: t.inkSoft)));
          }
          final (quiz, entries) = data;
          final answer = entries[quiz.entryId]!;
          return ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 24), children: [
            Text(l.quizQ.toUpperCase(), style: GFonts.label(t.inkSoft, size: 11)),
            const SizedBox(height: 6),
            Text(widget.raw, style: GFonts.korean(size: 30, color: t.ink)),
            const SizedBox(height: 14),
            for (final (i, id) in quiz.optionIds.indexed) ...[
              _Option(
                key: ValueKey('quiz-opt-$i'),
                label: entries[id]!.translationFor(tag).label,
                state: _picked == null
                    ? _OptState.idle
                    : quiz.isCorrect(i)
                        ? _OptState.right
                        : i == _picked
                            ? _OptState.wrong
                            : _OptState.dim,
                onTap: () => _answer(quiz, i),
              ),
              const SizedBox(height: 10),
            ],
            if (_correct != null) ...[
              const SizedBox(height: 6),
              Text(_correct! ? l.quizCorrect : l.quizWrong,
                  key: const ValueKey('quiz-result'),
                  style: GFonts.label(_correct! ? t.good : const Color(0xFFD64545), size: 12)),
              const SizedBox(height: 8),
              _Reveal(entry: answer, tag: tag),
              const SizedBox(height: 16),
              AddToDeckButton(
                entryId: answer.id,
                photo: widget.photo,
                fromQuizWrong: !_correct!,
                label: _correct! ? null : l.studyFirst,
              ),
            ],
          ]);
        },
      ),
    );
  }
}

enum _OptState { idle, right, wrong, dim }

class _Option extends StatelessWidget {
  const _Option({super.key, required this.label, required this.state, required this.onTap});

  final String label;
  final _OptState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    const danger = Color(0xFFD64545);
    final (border, fg, icon) = switch (state) {
      _OptState.right => (t.good, t.good, Icons.check_rounded),
      _OptState.wrong => (danger, danger, Icons.close_rounded),
      _OptState.idle || _OptState.dim => (t.line, t.ink, null),
    };
    return Opacity(
      opacity: state == _OptState.dim ? 0.55 : 1,
      child: Material(
        color: t.paper,
        shape: StadiumBorder(side: BorderSide(color: border, width: 2)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: state == _OptState.idle ? onTap : null,
          child: Semantics(
            selected: state == _OptState.right || state == _OptState.wrong,
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: Row(children: [
                Expanded(child: Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: fg))),
                if (icon != null) Icon(icon, color: fg, size: 22),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// 답을 고른 뒤 공개: 키워드·발음, 뜻, 한 문장(FR-QUIZ-03).
class _Reveal extends ConsumerWidget {
  const _Reveal({required this.entry, required this.tag});

  final SignEntry entry;
  final String tag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final tr = entry.translationFor(tag);
    Future<void> speak(SpeechKind k) => ref.read(speakTextProvider)(SpeechRequest(
        text: k == SpeechKind.keyword ? (entry.speechText ?? entry.keyword) : entry.sentenceKo,
        kind: k,
        entryId: entry.id));
    return Container(
      key: const ValueKey('quiz-reveal'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: t.paper, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(entry.keyword, style: GFonts.korean(size: 30, color: t.ink)),
          const SizedBox(width: 8),
          Text(entry.romanization, style: TextStyle(fontSize: 14, color: t.inkSoft)),
          const Spacer(),
          IconButton(
            tooltip: l.playPronunciation,
            onPressed: () => speak(SpeechKind.keyword),
            icon: GIcon(GIcons.speaker, size: 22, color: t.navy),
          ),
        ]),
        Text(tr.label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: t.ink)),
        const SizedBox(height: 4),
        Text(tr.meaning, style: TextStyle(fontSize: 14, height: 1.4, color: t.inkSoft)),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(entry.sentenceKo, style: GFonts.korean(size: 18, color: t.ink)),
              Text(tr.sentence, style: TextStyle(fontSize: 14, color: t.inkSoft)),
            ]),
          ),
          IconButton(
            tooltip: l.playSentence,
            onPressed: () => speak(SpeechKind.sentence),
            icon: GIcon(GIcons.speaker, size: 20, color: t.navy),
          ),
        ]),
      ]),
    );
  }
}
