import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../providers.dart';

/// 되돌리기 한 칸: 채점 기록과 그때 카드의 면(설계서 3.4).
final class _UndoEntry {
  const _UndoEntry({required this.logId, required this.face});

  final String logId;
  final CardFace face;
}

final class LearnState {
  const LearnState({
    required this.round,
    required this.displayedId,
    required this.cardKey,
    required this.face,
    required this.canUndo,
  });

  /// null = 공부할 카드가 없음(All caught up).
  final Round? round;

  /// 화면에 보이는 카드. 앞면 왼쪽(Again)으로 뒤집힌 카드는 회차 큐에서 이미 뒤로 갔지만
  /// 넘길 때까지 계속 보인다.
  final String? displayedId;

  /// 카드를 새로 보여줄 때마다 바뀐다(SwipeCardStack 상태 초기화).
  final int cardKey;
  final CardFace face;
  final bool canUndo;

  /// 진행선에 쓸 처리한 카드 수.
  int get doneCount => round?.done.length ?? 0;
  int get total => round?.entryIds.length ?? 0;
  bool get finished => round != null && displayedId == null;

  /// 뒤에 쌓여 보일 카드(최대 2장).
  List<String> get behindIds =>
      [for (final id in round?.queue ?? const <String>[]) if (id != displayedId) id].take(2).toList();
}

final learnControllerProvider = AsyncNotifierProvider<LearnController, LearnState>(LearnController.new);

class LearnController extends AsyncNotifier<LearnState> {
  final _undo = UndoStack<_UndoEntry>();
  Future<void>? _pending;
  int _key = 0;

  @override
  Future<LearnState> build() async {
    _undo.clear();
    final round = await ref.read(startRoundProvider)();
    return _show(round, CardFace.initial);
  }

  LearnState _show(Round? round, CardFace face) {
    _key++;
    return LearnState(
      round: round,
      displayedId: round?.current,
      cardKey: _key,
      face: face,
      canUndo: _undo.canUndo,
    );
  }

  /// 카드에서 채점 효과가 나왔을 때.
  void grade(Rating rating, CardFace faceBefore) {
    final s = state.value;
    final round = s?.round;
    if (s == null || round == null) return;
    _pending = () async {
      final out = await ref.read(gradeCardProvider)(round, rating);
      _undo.push(_UndoEntry(logId: out.logId, face: faceBefore));
      final now = state.value!;
      state = AsyncData(LearnState(
        round: out.round,
        displayedId: now.displayedId,
        cardKey: now.cardKey,
        face: now.face,
        canUndo: true,
      ));
    }();
  }

  /// 카드가 날아간 뒤: 다음 카드를 보여준다.
  Future<void> dismissed() async {
    await _pending;
    final s = state.value!;
    state = AsyncData(_show(s.round, CardFace.initial));
  }

  /// ↺: 마지막 채점을 되돌리고, 그 카드를 채점 전 면으로 다시 보여준다.
  Future<void> undo() async {
    await _pending;
    final s = state.value;
    if (s?.round == null || !_undo.canUndo) return;
    final entry = _undo.pop();
    final restored = await ref.read(undoLastGradeProvider)(s!.round!, entry.logId);
    state = AsyncData(_show(restored, entry.face));
  }

  /// 학습 범위를 바꿨을 때 등: 회차를 새로 만든다.
  Future<void> restart({bool replaceOpen = true}) async {
    await _pending;
    _undo.clear();
    final round = await ref.read(startRoundProvider)(replaceOpen: replaceOpen);
    state = AsyncData(_show(round, CardFace.initial));
  }
}

/// 카드 한 장을 그리는 데 필요한 것.
final class CardView {
  const CardView({
    required this.entry,
    required this.category,
    required this.image,
    required this.favorite,
    required this.hasClip,
  });

  final SignEntry entry;
  final Category category;
  final ImageAsset? image;
  final bool favorite;

  /// 팩 음성(1단계)이 있는지. 없으면 "기기 음성" 안내.
  final bool hasClip;
}

final cardViewProvider = FutureProvider.autoDispose.family<CardView?, String>((ref, entryId) async {
  final dict = ref.watch(dictionaryProvider);
  final entry = await dict.byId(entryId);
  if (entry == null) return null;
  final catalog = await dict.categories();
  final card = await ref.watch(studyRepositoryProvider).card(entryId);
  final state = await ref.watch(studyRepositoryProvider).state(entryId);
  // 여러 장이면 복습할 때마다 다른 사진(프로토타입 photoFor)
  final reps = state?.reps ?? 0;
  final imageId = entry.imageIds.isEmpty ? null : entry.imageIds[reps % entry.imageIds.length];
  return CardView(
    entry: entry,
    category: catalog.resolve(entry.categoryId),
    image: imageId == null ? null : await dict.image(imageId),
    favorite: card?.favorite ?? false,
    hasClip: entry.audio?.keyword != null,
  );
});

/// ☆ 토글 후 그 카드 보기를 다시 읽는다.
Future<void> toggleFavorite(WidgetRef ref, String entryId) async {
  await ref.read(toggleFavoriteProvider)(entryId);
  ref.invalidate(cardViewProvider(entryId));
}
