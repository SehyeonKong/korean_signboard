import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../providers.dart';
import 'undo_delete.dart';

/// 덱 화면 한 칸(설계서 7.5).
final class DeckItem {
  const DeckItem({required this.entry, required this.card, this.state, required this.photos});

  final SignEntry entry;
  final StudyCard card;
  final ReviewState? state;

  /// 사용자 사진(추가 순) 다음 팩 사진. 썸네일은 첫 장.
  final List<ImageAsset> photos;

  ImageAsset? get thumb => photos.firstOrNull;
  bool get inStreet => card.streetAddedAt != null;
}

/// 덱 화면 데이터. 사진·★·덱 넣고 빼기·나중에 보기가 바뀌면 invalidate한다.
final class DeckData {
  const DeckData({required this.catalog, required this.items, required this.unknowns, required this.now});

  final CategoryCatalog catalog;

  /// 팩 순서. 보관된(팩에서 사라진) 카드는 없다.
  final List<DeckItem> items;
  final List<UnknownSign> unknowns;
  final DateTime now;

  /// 덱에 든 카드 수(카테고리 칩).
  int countIn(String? categoryId) =>
      items.where((i) => i.card.studyable && (categoryId == null || i.entry.categoryId == categoryId)).length;

  DeckItem? byId(String id) => items.where((i) => i.entry.id == id).firstOrNull;
}

final deckDataProvider = FutureProvider.autoDispose<DeckData>((ref) async {
  ref.watch(packVersionProvider);
  final dict = ref.watch(dictionaryProvider);
  final study = ref.watch(studyRepositoryProvider);
  // 팩이 바뀌었을 수 있으니 미등록 간판을 먼저 다시 풀어 본다(FR-DECK-07, 몇 개뿐이라 가볍다).
  await ref.read(rematchUnknownsProvider)();
  final entries = await dict.all();
  final cards = await study.cards();
  final states = await study.states();
  final userPhotos = await study.allCardImages();
  final hidden = ref.watch(pendingDeletesProvider);
  final items = <DeckItem>[];
  for (final e in entries) {
    final card = cards[e.id] ?? StudyCard.absent(e.id);
    if (card.archived) continue;
    final photos = <ImageAsset>[
      for (final ci in userPhotos[e.id] ?? const <CardImage>[])
        if (!hidden.contains(ci.imageId)) ?await study.userImage(ci.imageId),
      for (final id in e.imageIds) ?await dict.image(id),
    ];
    items.add(DeckItem(entry: e, card: card, state: states[e.id], photos: photos));
  }
  return DeckData(
    catalog: await dict.categories(),
    items: items,
    unknowns: [for (final u in await study.unknowns()) if (!hidden.contains(u.id)) u],
    now: ref.read(clockProvider).now(),
  );
});
