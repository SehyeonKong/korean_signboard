import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../common/pack_image.dart';
import '../providers.dart';

/// 되돌리기 한 칸: 채점 기록과 그때 카드의 면(설계서 3.4).
final class _UndoEntry {
  const _UndoEntry({required this.logId, required this.face});

  final String logId;
  final CardFace face;
}

/// 학습 탭의 세 화면(설계서 7.2): 회차 → 도착 → 노선도.
enum LearnView { session, arrive, route }

final class LearnState {
  const LearnState({
    required this.view,
    required this.round,
    required this.displayedId,
    required this.cardKey,
    required this.face,
    required this.canUndo,
    this.arrival,
    this.flyFrom,
    this.routeVersion = 0,
  });

  final LearnView view;

  /// 열린 회차(도착 화면에서는 방금 끝난 회차). null = 없음.
  final Round? round;

  /// 화면에 보이는 카드. 앞면 왼쪽(Again)으로 뒤집힌 카드는 회차 큐에서 이미 뒤로 갔지만
  /// 넘길 때까지 계속 보인다.
  final String? displayedId;

  /// 카드를 새로 보여줄 때마다 바뀐다(SwipeCardStack 상태 초기화).
  final int cardKey;
  final CardFace face;
  final bool canUndo;

  /// 도착 화면 내용.
  final FinishResult? arrival;

  /// 노선도에서 비행기가 출발할 정거장(Next flight·자유 여행 고르기 직후 한 번).
  final String? flyFrom;

  /// 노선도를 다시 읽게 하는 번호.
  final int routeVersion;

  int get doneCount => round?.done.length ?? 0;
  int get total => round?.entryIds.length ?? 0;

  /// 뒤에 쌓여 보일 카드(최대 2장).
  List<String> get behindIds =>
      [for (final id in round?.queue ?? const <String>[]) if (id != displayedId) id].take(2).toList();

  LearnState copyWith({
    LearnView? view,
    Round? Function()? round,
    String? Function()? displayedId,
    int? cardKey,
    CardFace? face,
    bool? canUndo,
    FinishResult? Function()? arrival,
    String? Function()? flyFrom,
    int? routeVersion,
  }) =>
      LearnState(
        view: view ?? this.view,
        round: round == null ? this.round : round(),
        displayedId: displayedId == null ? this.displayedId : displayedId(),
        cardKey: cardKey ?? this.cardKey,
        face: face ?? this.face,
        canUndo: canUndo ?? this.canUndo,
        arrival: arrival == null ? this.arrival : arrival(),
        flyFrom: flyFrom == null ? this.flyFrom : flyFrom(),
        routeVersion: routeVersion ?? this.routeVersion,
      );
}

final learnControllerProvider = AsyncNotifierProvider<LearnController, LearnState>(LearnController.new);

class LearnController extends AsyncNotifier<LearnState> {
  final _undo = UndoStack<_UndoEntry>();
  Future<void>? _pending;
  int _key = 0;

  LearnState get _s => state.value!;

  @override
  Future<LearnState> build() async {
    _undo.clear();
    final round = await ref.read(startRoundProvider)();
    // 회차가 끝난 채로 저장돼 있으면(도착 화면 전에 앱을 닫음) 마저 끝낸다
    if (round != null && round.isFinished) {
      final result = await ref.read(finishRoundProvider)(round);
      return _arrive(round, result);
    }
    return round == null ? _route() : _session(round, CardFace.initial);
  }

  LearnState _session(Round round, CardFace face) => LearnState(
        view: LearnView.session,
        round: round,
        displayedId: round.current,
        cardKey: ++_key,
        face: face,
        canUndo: _undo.canUndo,
      );

  LearnState _arrive(Round round, FinishResult result) => LearnState(
        view: LearnView.arrive,
        round: round,
        displayedId: null,
        cardKey: ++_key,
        face: CardFace.initial,
        canUndo: false,
        arrival: result,
      );

  LearnState _route({String? flyFrom, Round? open}) => LearnState(
        view: LearnView.route,
        round: open,
        displayedId: open?.current,
        cardKey: ++_key,
        face: CardFace.initial,
        canUndo: false,
        flyFrom: flyFrom,
        routeVersion: _key,
      );

  // ---- 회차 ----

  /// 카드에서 채점 효과가 나왔을 때.
  void grade(Rating rating, CardFace faceBefore) {
    final round = state.value?.round;
    if (round == null) return;
    _pending = () async {
      final out = await ref.read(gradeCardProvider)(round, rating);
      _undo.push(_UndoEntry(logId: out.logId, face: faceBefore));
      state = AsyncData(_s.copyWith(round: () => out.round, canUndo: true));
    }();
  }

  /// 카드가 날아간 뒤: 다음 카드, 회차가 끝났으면 도착 화면.
  Future<void> dismissed() async {
    await _pending;
    final round = _s.round!;
    if (round.isFinished) {
      _undo.clear();
      final result = await ref.read(finishRoundProvider)(round);
      state = AsyncData(_arrive(round, result));
      return;
    }
    state = AsyncData(_session(round, CardFace.initial));
  }

  /// ↺: 마지막 채점을 되돌리고, 그 카드를 채점 전 면으로 다시 보여준다.
  Future<void> undo() async {
    await _pending;
    final round = state.value?.round;
    if (round == null || !_undo.canUndo) return;
    final entry = _undo.pop();
    final restored = await ref.read(undoLastGradeProvider)(round, entry.logId);
    state = AsyncData(_session(restored, entry.face));
  }

  /// 학습 범위를 바꿨을 때: 회차를 새로 만든다.
  Future<void> restart() async {
    await _pending;
    _undo.clear();
    final round = await ref.read(startRoundProvider)(replaceOpen: true);
    state = AsyncData(round == null ? _route() : _session(round, CardFace.initial));
  }

  // ---- 도착 ----

  /// Retry / Fly again: 같은 카드로 다시(정거장 그대로).
  Future<void> retry() async {
    final round = _s.round;
    if (round == null) return;
    final next = await ref.read(retryRoundProvider)(round);
    state = AsyncData(_session(next, CardFace.initial));
  }

  /// Next flight: 다음 정거장으로 바꾸고 노선도에서 비행. 완주했으면 노선도에서 고른다.
  Future<void> nextFlight() async {
    final from = _s.arrival?.stop?.id;
    final trip = await ref.read(nextFlightProvider)();
    state = AsyncData(_route(flyFrom: from != null && from != trip.currentStopId ? from : null));
  }

  // ---- 노선도 ----

  Future<void> openRoute() async {
    await _pending;
    state = AsyncData(_route(open: _s.round));
  }

  /// 고른 범위가 비었을 때 "전체 카드로": 범위를 All로 되돌리고 회차를 만든다(QA H2).
  Future<void> studyAll() async {
    final settings = ref.read(settingsProvider.notifier);
    final now = await ref.read(settingsProvider.future);
    await settings.save(now.copyWith(studyScope: const ScopeAll()));
    await restart();
  }

  /// "Fly to …" / "Back to …": 열린 회차가 있으면 이어하고, 없으면 새로 만든다.
  Future<void> fly() async {
    final round = await ref.read(startRoundProvider)();
    if (round == null) return;
    state = AsyncData(_session(round, CardFace.initial));
  }

  /// 자유 여행에서 정거장 고르기. 거부되면 false.
  Future<bool> chooseStop(String stopId) async {
    final current = (await ref.read(getRouteMapProvider)()).trip.currentStopId;
    final r = await ref.read(chooseStopProvider)(stopId);
    if (r is! StopChosen) return false;
    state = AsyncData(_route(flyFrom: current != stopId ? current : null));
    return true;
  }

  /// 비행 애니메이션이 끝났을 때(다시 그려도 날지 않게).
  void landed() {
    if (_s.flyFrom != null) state = AsyncData(_s.copyWith(flyFrom: () => null));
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
    this.photo,
  });

  final SignEntry entry;
  final Category category;
  final ImageAsset? image;

  /// [image]를 그릴 것. 없으면 팩 사진 경로로 그린다(사용자 사진은 ImageStore에서).
  final ImageProvider? photo;
  final bool favorite;

  /// 팩 음성(1단계)이 있는지. 없으면 "기기 음성" 안내.
  final bool hasClip;
}

final cardViewProvider = FutureProvider.autoDispose.family<CardView?, String>((ref, entryId) async {
  ref.watch(packVersionProvider);
  final dict = ref.watch(dictionaryProvider);
  final entry = await dict.byId(entryId);
  if (entry == null) return null;
  final catalog = await dict.categories();
  final card = await ref.watch(studyRepositoryProvider).card(entryId);
  final state = await ref.watch(studyRepositoryProvider).state(entryId);
  // 여러 장이면 복습할 때마다 다른 사진(프로토타입 photoFor). 사용자 사진이 먼저(FR-DECK, D50).
  final study = ref.watch(studyRepositoryProvider);
  final photos = <ImageAsset>[
    for (final ci in await study.cardImages(entryId)) ?await study.userImage(ci.imageId),
    for (final id in entry.imageIds) ?await dict.image(id),
  ];
  final reps = state?.reps ?? 0;
  final image = photos.isEmpty ? null : photos[reps % photos.length];
  return CardView(
    entry: entry,
    category: catalog.resolve(entry.categoryId),
    image: image,
    photo: image == null ? null : photoImage(image, ref.watch(imageStoreProvider)),
    favorite: card?.favorite ?? false,
    hasClip: entry.audio?.keyword != null,
  );
});

/// ☆ 토글 후 그 카드 보기를 다시 읽는다.
Future<void> toggleFavorite(WidgetRef ref, String entryId) async {
  await ref.read(toggleFavoriteProvider)(entryId);
  ref.invalidate(cardViewProvider(entryId));
}

/// 노선도 데이터(routeVersion이 바뀌면 다시 읽는다).
final routeMapProvider = FutureProvider.autoDispose.family<RouteMap, int>(
  (ref, _) => ref.read(getRouteMapProvider)(),
);

/// [scope]로 지금 회차를 만들면 나올 카드(비었으면 회차를 만들 수 없음).
Future<List<String>> planFor(T Function<T>(ProviderListenable<T>) read, StudyScope scope) async {
  final study = read(studyRepositoryProvider);
  final dict = read(dictionaryProvider);
  final stops = await dict.stops();
  final trip = await study.trip() ?? TripProgress.begin(stops, DateTime.utc(1970));
  return RoundPlanner.plan(
    entries: await dict.all(),
    catalog: await dict.categories(),
    cards: await study.cards(),
    states: await study.states(),
    scope: scope,
    stopOrder: stops.ids,
    currentStopId: trip.currentStopId,
    reachedStopIds: trip.reachedStopIds,
    now: read(clockProvider).now(),
    visit: (await study.profile()).effectiveVisit,
    freeTravel: trip.isComplete,
  );
}

/// 노선도의 "Fly to"에 쓸: 열린 회차가 없을 때 새 회차를 만들 카드가 있는지.
final hasNextRoundProvider = FutureProvider.autoDispose.family<bool, int>((ref, _) async {
  final scope = (await ref.read(settingsRepositoryProvider).load()).studyScope;
  return (await planFor(ref.read, scope)).isNotEmpty;
});

/// 노선도: 고른 범위가 비어서 회차를 못 만들 때(전체로는 만들 수 있을 때) 그 범위. QA H2.
final emptyScopeProvider = FutureProvider.autoDispose.family<StudyScope?, int>((ref, _) async {
  final scope = (await ref.read(settingsRepositoryProvider).load()).studyScope;
  if (scope is ScopeAll || (await planFor(ref.read, scope)).isNotEmpty) return null;
  return (await planFor(ref.read, const ScopeAll())).isEmpty ? null : scope;
});
