import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

import '../../builders/builders.dart';

Translation en(String label, String meaning) => Translation(label: label, meaning: meaning, sentence: '-');

final entries = [
  SignEntryBuilder().id('bunsik').keyword('분식').category('food').images(['b1', 'b2', 'b3']).related(['tteokbokki'])
      .translations({'en': en('Snack bar', 'Cheap Korean snacks like tteokbokki.')}).build(),
  SignEntryBuilder().id('tteokbokki').keyword('떡볶이').category('food').images(['t1'])
      .translations({'en': en('Tteokbokki', 'Spicy rice cakes.')}).build(),
  SignEntryBuilder().id('gimbap').keyword('김밥').category('food')
      .translations({'en': en('Gimbap', 'Rice rolls in seaweed.')}).build(),
  SignEntryBuilder().id('jokbal').keyword('족발').category('food')
      .translations({'en': en('Pig trotters', 'Braised pork feet.')}).build(),
  SignEntryBuilder().id('miyongsil').keyword('미용실').aliases(['헤어샵']).category('services')
      .translations({'en': en('Hair salon', 'Hair salon. A newer word for the same place.')}).build(),
  SignEntryBuilder().id('ibalso').keyword('이발소').category('services')
      .translations({'en': en('Barber shop', 'Men get their hair cut here.')}).build(),
  SignEntryBuilder().id('yakguk').keyword('약국').category('medical').images(['y1'])
      .translations({'en': en('Pharmacy', 'Pharmacy in Seoul and Busan.')}).build(),
];

MatchResult match(String id, String text, (int, int) span) =>
    MatchResult(entry: entries.firstWhere((e) => e.id == id), kind: MatchKind.partial, matchedText: text, span: span);

List<String> ids(List<SimilarItem> l) => [for (final i in l) '${i.entry.id}${i.imageId == null ? '' : '/${i.imageId}'}'];

void main() {
  final index = SimilarSigns.build(entries);

  group('AC-42', () {
    test('"행복분식" → 분식의 다른 사진이 먼저, 최대 6개', () {
      final out = index.find(match: match('bunsik', '분식', (2, 4)), raw: '행복분식');
      expect(out.length, lessThanOrEqualTo(6));
      expect(ids(out).take(3), ['bunsik/b1', 'bunsik/b2', 'bunsik/b3']);
      expect(ids(out)[3], 'tteokbokki/t1', reason: '② related');
    });

    test('같은 입력은 늘 같은 순서', () {
      List<String> run() => ids(index.find(match: match('bunsik', '분식', (2, 4)), raw: '행복분식', mtEn: 'Happy Snack Bar'));
      expect(run(), run());
    });

    test('"루나헤어"(사전 없음) + 번역 "Luna Hair" → 미용실이 들어 있다', () {
      final out = index.find(raw: '루나헤어', mtEn: 'Luna Hair');
      expect(ids(out), contains('miyongsil'));
    });
  });

  test('③ 원문 bigram이 키워드·별칭과 Jaccard 0.25 이상', () {
    // 헤어샵 bigram {헤어, 어샵}, 루나헤어 {루나, 나헤, 헤어} → 1/4
    final out = index.find(raw: '루나헤어');
    expect(out.single.entry.id, 'miyongsil');
    expect(out.single.reason, SimilarReason.bigram);
  });

  test('④ 번역 단어: label이 meaning보다 높고, 불용어·지명·짧은 단어는 무시', () {
    final out = index.find(raw: '머리', mtEn: 'The hair cut in Seoul');
    expect(ids(out), ['miyongsil', 'ibalso'], reason: '미용실 label의 hair 2점 > 이발소 meaning의 hair 1점(cut은 4글자 미만)');
    expect(index.find(raw: '서울', mtEn: 'Seoul Busan Korea in on'), isEmpty);
  });

  test('④ 단수형으로 맞춘다', () {
    expect(ids(index.find(raw: '가', mtEn: 'Pharmacies')), isEmpty, reason: 'ies는 그대로 둔다(단순 규칙)');
    expect(ids(index.find(raw: '가', mtEn: 'Snack bars')), contains('bunsik/b1'), reason: '대표 사진 = 팩 첫 사진');
  });

  test('⑤ 같은 카테고리(점수 낮음), 매칭 항목 자신은 ②~⑤에서 빠진다', () {
    final out = index.find(match: match('bunsik', '분식', (0, 2)), raw: '분식');
    final rest = ids(out).where((x) => !x.startsWith('bunsik/')).toList();
    expect(rest, ['tteokbokki/t1', 'gimbap', 'jokbal']);
    expect(out.where((i) => i.entry.id == 'bunsik' && i.imageId == null), isEmpty);
  });

  test('같은 항목은 가장 높은 점수 하나만', () {
    final out = index.find(match: match('bunsik', '분식', (0, 2)), raw: '떡볶이분식', mtEn: 'Tteokbokki snack bar');
    expect(out.where((i) => i.entry.id == 'tteokbokki'), hasLength(1));
    expect(out.firstWhere((i) => i.entry.id == 'tteokbokki').reason, SimilarReason.related);
  });

  test('사용자 사진이 팩 사진보다 먼저', () {
    final out = index.find(match: match('bunsik', '분식', (0, 2)), raw: '분식', userImages: ['u1']);
    expect(ids(out).take(2), ['bunsik/u1', 'bunsik/b1']);
  });

  test('매칭 항목 사진이 1장뿐이면 자기 자신은 빼고, 사용자 사진과 합쳐 2장이면 넣는다', () {
    final alone = index.find(match: match('yakguk', '약국', (0, 2)), raw: '약국');
    expect(alone.where((i) => i.entry.id == 'yakguk'), isEmpty);
    final withUser = index.find(match: match('yakguk', '약국', (0, 2)), raw: '약국', userImages: ['u1']);
    expect(ids(withUser).take(2), ['yakguk/u1', 'yakguk/y1']);
  });

  test('결과가 없으면 빈 목록', () => expect(index.find(raw: '가나다'), isEmpty));
}
