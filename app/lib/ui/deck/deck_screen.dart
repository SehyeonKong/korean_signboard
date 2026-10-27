import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ganpan_core/ganpan_core.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../camera/sign_sheets.dart';
import '../common/chips.dart';
import '../common/ganpan_icons.dart';
import '../common/pack_image.dart';
import '../common/paper.dart';
import '../common/sign_photo.dart';
import '../common/stars.dart';
import '../common/tokens.dart';
import '../common/typography.dart';
import '../learn/learn_controller.dart';
import '../providers.dart';
import 'deck_data.dart';
import 'undo_delete.dart';

enum DeckTab { decks, favs, street, unknown }

/// 덱(설계서 7.5, 프로토타입 '모은 우표 한 쪽'): Decks(카테고리 칩) | ★ | My Street | Unknown.
class DeckScreen extends ConsumerStatefulWidget {
  const DeckScreen({super.key});

  @override
  ConsumerState<DeckScreen> createState() => _DeckScreenState();
}

class _DeckScreenState extends ConsumerState<DeckScreen> {
  var _tab = DeckTab.decks;
  String? _cat;

  String get _lang => Localizations.localeOf(context).languageCode == 'zh' ? 'zh' : 'en';

  Future<void> _study(StudyScope scope) async {
    // 지금 공부할 카드가 없는 덱이면 범위를 바꾸지 않는다(하던 회차를 닫고 막힌 화면으로 가지 않게, QA H2).
    if ((await planFor(ref.read, scope)).isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).deckNothingDue)));
      }
      return;
    }
    final settings = await ref.read(settingsProvider.future);
    await ref.read(settingsProvider.notifier).save(settings.copyWith(studyScope: scope));
    await ref.read(learnControllerProvider.notifier).restart();
    if (mounted) context.go('/learn');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final data = ref.watch(deckDataProvider).value;
    return Scaffold(
      body: GroundBackground(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                sliver: SliverList.list(
                  children: [
                    Text(
                      l.tabDeck,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: t.gInk),
                    ),
                    const SizedBox(height: 12),
                    _Seg(
                      value: _tab,
                      labels: {
                        DeckTab.decks: l.deckDecks,
                        DeckTab.favs: l.deckFavs,
                        DeckTab.street: l.deckStreet,
                        DeckTab.unknown: l.deckUnknown,
                      },
                      onChanged: (v) => setState(() => _tab = v),
                    ),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
              if (data != null) ..._body(context, data),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _body(BuildContext context, DeckData data) {
    final l = AppLocalizations.of(context);
    final tag = Localizations.localeOf(context).toLanguageTag();
    switch (_tab) {
      case DeckTab.decks:
        final items = [
          for (final i in data.items)
            // 덱에서 뺀 카드도 흐리게 보인다(되돌릴 수 있게, 프로토타입 .cell.out).
            if (_cat == null || i.entry.categoryId == _cat) i,
        ];
        return [
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  GChip(
                    key: const ValueKey('cat-all'),
                    label: '${l.deckAll} · ${data.countIn(null)}',
                    selected: _cat == null,
                    onTap: () => setState(() => _cat = null),
                  ),
                  for (final c in data.catalog.ordered) ...[
                    const SizedBox(width: 8),
                    GChip(
                      key: ValueKey('cat-${c.id}'),
                      label: '${c.nameFor(tag)} · ${data.countIn(c.id)}',
                      dot: context.categoryColor(c),
                      selected: _cat == c.id,
                      onTap: () => setState(() => _cat = c.id),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (_cat != null) _studyButton(l.studyThisDeck, ScopeCategory(_cat!)),
          _grid(context, data, items),
        ];
      case DeckTab.favs:
        final items = [
          for (final i in data.items)
            if (i.card.favorite) i,
        ];
        return items.isEmpty
            ? [_empty(context, GIcons.star, l.noFav)]
            : [_studyButton(l.studyThisDeck, const ScopeFavorites()), _grid(context, data, items)];
      case DeckTab.street:
        final items = [
          for (final i in data.items)
            if (i.inStreet) i,
        ]..sort((a, b) => b.card.streetAddedAt!.compareTo(a.card.streetAddedAt!));
        return items.isEmpty
            ? [_empty(context, GIcons.camera, l.noStreet)]
            : [_studyButton(l.studyThisDeck, const ScopeMyStreet()), _grid(context, data, items)];
      case DeckTab.unknown:
        return data.unknowns.isEmpty
            ? [_empty(context, GIcons.help, l.noUnknown)]
            : [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.separated(
                    itemCount: data.unknowns.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) => _UnknownRow(
                      sign: data.unknowns.reversed.elementAt(i),
                      matched: data.byId(data.unknowns.reversed.elementAt(i).matchedEntryId ?? ''),
                      lang: _lang,
                    ),
                  ),
                ),
              ];
    }
  }

  Widget _studyButton(String label, StudyScope scope) {
    final t = context.tokens;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      sliver: SliverToBoxAdapter(
        child: Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const ValueKey('study-deck'),
            onPressed: () => _study(scope),
            style: TextButton.styleFrom(foregroundColor: t.gInk),
            icon: const Icon(Icons.play_arrow_rounded, size: 20),
            label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ),
      ),
    );
  }

  Widget _grid(BuildContext context, DeckData data, List<DeckItem> items) => SliverPadding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    sliver: SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 14,
        childAspectRatio: 0.74,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) => _StampCell(
        item: items[i],
        index: i,
        now: data.now,
        catalog: data.catalog,
        onTap: () => showSignSheet(context, DeckCardPage(entryId: items[i].entry.id), lang: _lang),
      ),
    ),
  );

  Widget _empty(BuildContext context, String icon, String text) {
    final t = context.tokens;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(28, 40, 28, 0),
      sliver: SliverToBoxAdapter(
        child: Column(
          children: [
            GIcon(icon, size: 40, color: t.accent),
            const SizedBox(height: 10),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(color: t.gMuted, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

/// 사진을 못 읽으면(지워졌거나 깨짐) 빈 칸.
Widget _noPhoto(BuildContext context, Object error, StackTrace? stack) => ColoredBox(color: context.tokens.paperAlt);

/// 위는 네 칸 알약형 탭(선택 = 남색).
class _Seg<T> extends StatelessWidget {
  const _Seg({required this.value, required this.labels, required this.onChanged});

  final T value;
  final Map<T, String> labels;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.paper,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Color(0x2214213D), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Row(
        children: [
          for (final MapEntry(key: k, value: label) in labels.entries)
            // 칸 폭을 글자 길이에 맞춘다(★ FAVORITES가 옆 칸과 붙지 않게, QA L6)
            Expanded(
              flex: label.length + 4,
              child: Semantics(
                selected: k == value,
                button: true,
                child: GestureDetector(
                  key: ValueKey('deck-tab-${k is Enum ? k.name : k}'),
                  onTap: () => onChanged(k),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: k == value ? t.sel : Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          label.toUpperCase(),
                          style: GFonts.label(k == value ? t.selInk : t.inkSoft, size: 11),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 우표 한 장: 톱니 가장자리, 살짝 기울임, 사진, ★, 키워드, 카테고리 점 + label, My Street·복습일.
class _StampCell extends ConsumerWidget {
  const _StampCell({
    required this.item,
    required this.index,
    required this.now,
    required this.catalog,
    required this.onTap,
  });

  final DeckItem item;
  final int index;
  final DateTime now;
  final CategoryCatalog catalog;
  final VoidCallback onTap;

  static const _tilt = [-1.2, 1.0, 0.8, -0.8];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final tag = Localizations.localeOf(context).toLanguageTag();
    final e = item.entry;
    final thumb = item.thumb;
    final store = ref.watch(imageStoreProvider);
    final s = item.state;
    final due = s == null
        ? l.dueNew
        : !s.due.isAfter(now)
        ? l.dueNow
        : l.dueInDays((s.due.difference(now).inHours / 24).ceil());
    return Opacity(
      opacity: item.card.inDeck ? 1 : 0.5,
      child: Transform.rotate(
        angle: _tilt[index % 4] * 3.14159 / 180,
        child: GestureDetector(
          key: ValueKey('deck-cell-${e.id}'),
          onTap: onTap,
          child: CustomPaint(
            painter: _PerforationPainter(color: t.paper),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: thumb == null
                              ? ColoredBox(
                                  color: t.paperAlt,
                                  child: Center(
                                    child: Text(e.keyword, style: GFonts.korean(size: 22, color: t.ink)),
                                  ),
                                )
                              : SignPhoto(image: photoImage(thumb, store), box: thumb.keywordBox, showBox: false),
                        ),
                        if (item.card.favorite) Positioned(top: 6, right: 6, child: starIcon(t.fav, 18)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    e.keyword,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GFonts.korean(size: 20, color: t.ink),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: context.categoryColor(catalog.resolve(e.categoryId)),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          e.translationFor(tag).label.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GFonts.label(t.inkSoft, size: 10),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      if (item.inStreet) _Pill(l.deckStreet, bg: t.accent, fg: Colors.white),
                      if (!item.card.inDeck)
                        _Pill(l.outOfDeck, bg: t.line, fg: t.inkSoft)
                      else
                        _Pill(due, bg: t.paperAlt, fg: t.inkSoft),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, {required this.bg, required this.fg});

  final String text;
  final Color bg, fg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
    child: Text(text, style: GFonts.label(fg, size: 9)),
  );
}

/// 우표 톱니: 흰 사각형 가장자리를 반원으로 따낸다(프로토타입 radial-gradient 11px 간격).
class _PerforationPainter extends CustomPainter {
  const _PerforationPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const step = 11.0, r = 3.4;
    final body = Path()..addRect(Offset.zero & size);
    final holes = Path();
    for (var x = step / 2; x < size.width; x += step) {
      holes
        ..addOval(Rect.fromCircle(center: Offset(x, 0), radius: r))
        ..addOval(Rect.fromCircle(center: Offset(x, size.height), radius: r));
    }
    for (var y = step / 2; y < size.height; y += step) {
      holes
        ..addOval(Rect.fromCircle(center: Offset(0, y), radius: r))
        ..addOval(Rect.fromCircle(center: Offset(size.width, y), radius: r));
    }
    final stamp = Path.combine(PathOperation.difference, body, holes);
    canvas.drawShadow(stamp, const Color(0xFF14213D), 4, false);
    canvas.drawPath(stamp, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PerforationPainter old) => old.color != color;
}

/// Unknown 한 줄: 사진, 원문, 그때 기계 번역, 사전에 생겼으면 배지(누르면 그 카드), 지우기.
class _UnknownRow extends ConsumerWidget {
  const _UnknownRow({required this.sign, required this.matched, required this.lang});

  final UnknownSign sign;
  final DeckItem? matched;
  final String lang;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final store = ref.watch(imageStoreProvider);
    final m = matched;
    return Material(
      color: t.paper,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: ValueKey('unknown-${sign.id}'),
        borderRadius: BorderRadius.circular(14),
        onTap: m == null ? null : () => showSignSheet(context, DeckCardPage(entryId: m.entry.id), lang: lang),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 84,
                  height: 64,
                  child: sign.imageId == null
                      ? ColoredBox(
                          color: t.paperAlt,
                          child: Center(child: GIcon(GIcons.help, size: 24, color: t.inkSoft)),
                        )
                      : Image(image: StoreImage(store, sign.imageId!), fit: BoxFit.cover, errorBuilder: _noPhoto),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sign.rawText, style: GFonts.korean(size: 18, color: t.ink)),
                    if (sign.machineTranslation != null)
                      Text(sign.machineTranslation!, style: TextStyle(fontSize: 14, color: t.ink)),
                    const SizedBox(height: 2),
                    if (m != null)
                      Text(
                        '✓ ${l.nowInDictionary} · ${m.entry.keyword}',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: t.good),
                      )
                    else
                      Text(
                        '${sign.machineTranslation == null ? '' : '${l.mtLabel} · '}${l.notIn}',
                        style: TextStyle(fontSize: 12, color: t.inkSoft),
                      ),
                  ],
                ),
              ),
              IconButton(
                key: ValueKey('unknown-delete-${sign.id}'),
                tooltip: l.deleteItem,
                onPressed: () {
                  final container = ProviderScope.containerOf(context);
                  deleteWithUndo(context, sign.id, () async {
                    await container.read(deleteUnknownSignProvider)(sign.id);
                    container.invalidate(deckDataProvider);
                  });
                },
                icon: Icon(Icons.delete_outline, color: t.inkSoft),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
