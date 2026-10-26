import 'dart:typed_data';

import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

import '../builders/builders.dart';
import '../fakes/fakes.dart';

final _t0 = DateTime.utc(2026, 10, 26, 9);

Category _cat(String id, int order) => Category(
      id: id,
      order: order,
      name: {'en': id},
      kind: CategoryKind.place,
      essential: false,
      light: const Rgb(0, 0, 0),
      dark: const Rgb(0, 0, 0),
    );

SignEntry _e(String id, String keyword, String cat, String label) => SignEntryBuilder()
    .id(id)
    .keyword(keyword)
    .category(cat)
    .translations({'en': Translation(label: label, meaning: '$label.', sentence: '')})
    .build();

final _entries = [
  _e('bunsik', '분식', 'food', 'Snack bar'),
  _e('gukbap', '국밥', 'food', 'Rice soup'),
  _e('yakguk', '약국', 'medical', 'Pharmacy'),
  _e('chulgu', '출구', 'transit', 'Exit'),
  _e('eunhaeng', '은행', 'services', 'Bank'),
  for (var i = 0; i < 12; i++) _e('g$i', '가나다$i', 'services', 'G$i'),
];

final class _World {
  final repo = InMemoryStudyRepository();
  final dict = InMemoryDictionary(
    entries: _entries,
    categories: CategoryCatalog([_cat('food', 1), _cat('medical', 2), _cat('transit', 3), _cat('services', 4)]),
    stops: StopCatalog(regions: const [], stops: const [Stop(id: 'incheon', order: 100, regionId: 'r', name: {'en': 'i'})]),
  );
  final settings = InMemorySettingsRepository();
  final clock = MutableClock(_t0);
  final ids = SeqIdGenerator();
  late final images = InMemoryImageStore(now: clock.now);

  AddSignToDeck get add => AddSignToDeck(study: repo, images: images, clock: clock);
  SetInDeck get setInDeck => SetInDeck(study: repo, clock: clock);
  RemoveCardPhoto get removePhoto => RemoveCardPhoto(study: repo, images: images);
  StartRound get startRound => StartRound(study: repo, dictionary: dict, settings: settings, clock: clock, ids: ids);
  AnswerQuiz get answer => AnswerQuiz(study: repo, clock: clock, ids: ids);
  BuildQuiz quiz(List<int> r) => BuildQuiz(dictionary: dict, random: ScriptedRandom(r));
  SaveUnknownSign get saveUnknown => SaveUnknownSign(study: repo, images: images, clock: clock, ids: ids);
  DeleteUnknownSign get deleteUnknown => DeleteUnknownSign(study: repo, images: images);
}

Uint8List _jpeg(int n) => Uint8List.fromList(List.filled(n, 7));

void main() {
  group('AddSignToDeck', () {
    test('AC-19: 처음 추가 → My Street에 들고 사진이 붙는다, 다음 회차 범위 MyStreet에 나온다', () async {
      final w = _World();
      const box = NormRect(x: .2, y: .3, w: .5, h: .2);
      expect(await w.add('yakguk', jpeg: _jpeg(10), keywordBox: box), AddResult.added);
      final card = (await w.repo.card('yakguk'))!;
      expect((card.inDeck, card.streetAddedAt), (true, _t0));
      final imgs = await w.repo.cardImages('yakguk');
      expect(imgs.single.imageId, 'img-1');
      final asset = (await w.repo.userImage('img-1'))!;
      expect((asset.source, asset.keywordBox), (ImageSource.user, box));
      expect(await w.images.read('img-1'), _jpeg(10));

      await w.settings.save((await w.settings.load()).copyWith(studyScope: const ScopeMyStreet()));
      expect((await w.startRound())!.queue, ['yakguk']);
    });

    test('AC-20: 다시 추가 → 카드 수 그대로, 사진 +1, SRS 상태 그대로', () async {
      final w = _World();
      await w.add('yakguk', jpeg: _jpeg(10));
      final st = ReviewState(entryId: 'yakguk', phase: SrsPhase.review, due: _t0.add(const Duration(days: 3)), reps: 2);
      await w.repo.putState(st);
      final before = await w.repo.card('yakguk');
      w.clock.advance(const Duration(hours: 1));

      expect(await w.add('yakguk', jpeg: _jpeg(20)), AddResult.photoAdded);
      expect((await w.repo.cards()).length, 1);
      expect(await w.repo.card('yakguk'), before);
      expect((await w.repo.cardImages('yakguk')).map((i) => i.imageId), ['img-1', 'img-2']);
      expect(await w.repo.state('yakguk'), st);
      expect(await w.add('yakguk'), AddResult.alreadyInDeck);
    });

    test('덱에서 뺀 카드를 다시 추가하면 복원(added), 처음 추가 시각은 유지', () async {
      final w = _World();
      await w.add('yakguk');
      await w.setInDeck('yakguk', inDeck: false);
      expect((await w.repo.card('yakguk'))!.inDeck, isFalse);
      w.clock.advance(const Duration(days: 1));
      expect(await w.add('yakguk'), AddResult.added);
      final c = (await w.repo.card('yakguk'))!;
      expect((c.inDeck, c.streetAddedAt), (true, _t0));
    });

    test('사진 저장이 실패하면 DB는 그대로', () async {
      final w = _World();
      w.images.failNextSave = true;
      await expectLater(w.add('yakguk', jpeg: _jpeg(5)), throwsStateError);
      expect(await w.repo.card('yakguk'), isNull);
    });

    test('DB가 실패하면 써 둔 사진 파일을 지운다', () async {
      final w = _World();
      w.repo.failNextCardImage = true;
      await expectLater(w.add('yakguk', jpeg: _jpeg(5)), throwsStateError);
      expect(w.images.ids, isEmpty);
      expect(await w.repo.cardImages('yakguk'), isEmpty);
    });
  });

  group('SetInDeck·RemoveCardPhoto', () {
    test('덱에서 빼도 복습 상태와 기록은 남는다(FR-DECK-06), 행이 없으면 만든다', () async {
      final w = _World();
      final st = ReviewState(entryId: 'bunsik', phase: SrsPhase.review, due: _t0);
      await w.repo.putState(st);
      await w.setInDeck('bunsik', inDeck: false);
      expect((await w.repo.card('bunsik'))!.inDeck, isFalse);
      expect(await w.repo.state('bunsik'), st);
      await w.setInDeck('bunsik', inDeck: true);
      expect((await w.repo.card('bunsik'))!.studyable, isTrue);
    });

    test('사진 지우기: 링크·메타·파일 모두', () async {
      final w = _World();
      await w.add('yakguk', jpeg: _jpeg(10));
      await w.add('yakguk', jpeg: _jpeg(11));
      await w.removePhoto('yakguk', 'img-1');
      expect((await w.repo.cardImages('yakguk')).map((i) => i.imageId), ['img-2']);
      expect(await w.repo.userImage('img-1'), isNull);
      expect(w.images.ids, {'img-2'});
    });
  });

  group('퀴즈', () {
    test('AC-21: 보기 4개, 정답 정확히 1개', () async {
      final w = _World();
      final q = (await w.quiz([0, 0, 0, 1])('bunsik', locale: 'en'))!;
      expect(q.optionIds, hasLength(4));
      expect(q.optionIds.where((id) => id == 'bunsik'), hasLength(1));
      expect(q.optionIds[q.correctIndex], 'bunsik');
      expect(await w.quiz([])('nope', locale: 'en'), isNull);
    });

    test('AC-22: 답만 하면 SRS 기록 없음, 틀린 뒤 추가하면 다음 회차 첫 카드', () async {
      final w = _World();
      final q = (await w.quiz([0, 0, 0, 0])('chulgu', locale: 'en'))!;
      final wrong = (q.correctIndex + 1) % 4;
      expect(await w.answer(q, wrong), isFalse);
      expect(await w.repo.logs('chulgu'), isEmpty);
      expect(await w.repo.state('chulgu'), isNull);
      expect((await w.repo.quizLogs()).single.correct, isFalse);

      await w.add('chulgu', fromQuizWrong: true);
      expect(await w.repo.priority(), ['chulgu']);
      final round = (await w.startRound())!;
      expect(round.queue.first, 'chulgu');
      expect(await w.repo.priority(), isEmpty);
    });

    test('맞힌 뒤 추가하거나 이미 덱에 있으면 우선 큐에 안 넣는다', () async {
      final w = _World();
      await w.add('chulgu');
      await w.add('chulgu', fromQuizWrong: true);
      await w.add('bunsik');
      expect(await w.repo.priority(), isEmpty);
    });
  });

  group('미등록 간판', () {
    test('저장: 정규화 글자로 중복을 막고, 사진이 없던 항목엔 사진만 붙인다', () async {
      final w = _World();
      final (sign: a, result: ra) = await w.saveUnknown(' 행복 상회 ', machineTranslation: 'Happy store', mtLocale: 'en');
      expect(ra, SaveResult.saved);
      expect((a.rawText, a.normalized, a.imageId, a.savedAt), ('행복 상회', '행복상회', null, _t0));
      final (sign: b, result: rb) = await w.saveUnknown('행복상회', jpeg: _jpeg(3));
      expect(rb, SaveResult.photoAdded);
      expect(b.id, a.id);
      expect(b.imageId, 'img-1');
      expect(b.machineTranslation, 'Happy store');
      final (sign: c, result: rc) = await w.saveUnknown('행복상회', jpeg: _jpeg(4));
      expect(rc, SaveResult.alreadySaved);
      expect(c, b);
      expect(w.images.ids, {'img-1'});
      expect(await w.repo.unknowns(), [b]);
    });

    test('AC-23: 팩에 키워드가 생기면 다시 매칭, 빠지면 표시를 지운다', () async {
      final w = _World();
      await w.saveUnknown('행복상회');
      await w.saveUnknown('ZZZ');
      final resolver = LocalDictionaryResolver(w.dict);
      final rematch = RematchUnknowns(study: w.repo, resolver: resolver);
      expect(await rematch(), 0);

      w.dict.replace(entries: [..._entries, _e('sanghoe', '상회', 'services', 'Shop')]);
      expect(await rematch(), 1);
      expect((await w.repo.unknowns()).map((u) => u.matchedEntryId), ['sanghoe', null]);
      expect(await rematch(), 0);

      w.dict.replace(entries: _entries);
      expect(await rematch(), 0);
      expect((await w.repo.unknowns()).first.matchedEntryId, isNull);
      await resolver.dispose();
    });

    test('지우기: 행과 사진 모두', () async {
      final w = _World();
      final (sign: u, result: _) = await w.saveUnknown('행복상회', jpeg: _jpeg(3));
      await w.deleteUnknown(u.id);
      expect(await w.repo.unknowns(), isEmpty);
      expect(await w.repo.userImage('img-1'), isNull);
      expect(w.images.ids, isEmpty);
      await w.deleteUnknown('none');
    });
  });
}
