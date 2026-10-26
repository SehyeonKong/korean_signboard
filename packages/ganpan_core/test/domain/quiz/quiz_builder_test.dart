import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

import '../../builders/builders.dart';

SignEntry _e(String id, String cat, String label, {String zh = ''}) => SignEntryBuilder()
    .id(id)
    .category(cat)
    .translations({
      'en': Translation(label: label, meaning: '', sentence: ''),
      if (zh.isNotEmpty) 'zh-Hans': Translation(label: zh, meaning: '', sentence: ''),
    })
    .build();

/// 항상 0번째를 고른다.
int _first(int max) => 0;

void main() {
  final answer = _e('bunsik', 'food', 'Snack bar');

  test('오답 3개는 다른 카테고리에서, 정답 자리는 마지막 난수', () {
    final entries = [
      answer,
      _e('gukbap', 'food', 'Rice soup'),
      _e('yakguk', 'medical', 'Pharmacy'),
      _e('chulgu', 'transit', 'Exit'),
      _e('eunhaeng', 'services', 'Bank'),
    ];
    final draws = [0, 0, 0, 2];
    var i = 0;
    final q = QuizBuilder.build(answer: answer, entries: entries, locale: 'en', nextInt: (_) => draws[i++])!;
    expect(q.optionIds, ['yakguk', 'chulgu', 'bunsik', 'eunhaeng']);
    expect(q.correctIndex, 2);
    expect(q.isCorrect(2), isTrue);
    expect(q.optionIds.where((id) => id == 'bunsik'), hasLength(1));
  });

  test('label이 정답·서로와 겹치면 건너뛴다(대소문자·공백 무시)', () {
    final entries = [
      answer,
      _e('bunsikjip', 'chain', 'snack bar '),
      _e('a', 'medical', 'Pharmacy'),
      _e('b', 'services', 'pharmacy'),
      _e('c', 'transit', 'Exit'),
      _e('d', 'info', 'Toilet'),
    ];
    final q = QuizBuilder.build(answer: answer, entries: entries, locale: 'en', nextInt: _first)!;
    expect(q.optionIds, ['bunsik', 'a', 'c', 'd']);
  });

  test('다른 카테고리가 모자라면 같은 카테고리에서 채운다', () {
    final entries = [
      answer,
      _e('gukbap', 'food', 'Rice soup'),
      _e('mandu', 'food', 'Dumplings'),
      _e('yakguk', 'medical', 'Pharmacy'),
    ];
    final q = QuizBuilder.build(answer: answer, entries: entries, locale: 'en', nextInt: _first)!;
    expect(q.optionIds.toSet(), {'bunsik', 'yakguk', 'gukbap', 'mandu'});
    expect(q.optionIds[1], 'yakguk');
  });

  test('보기가 4개가 안 되면 null', () {
    final entries = [answer, _e('yakguk', 'medical', 'Pharmacy'), _e('c', 'transit', 'Exit')];
    expect(QuizBuilder.build(answer: answer, entries: entries, locale: 'en', nextInt: _first), isNull);
  });

  test('label 비교는 지금 언어 기준(zh-Hans에서만 겹침)', () {
    final a = _e('bunsik', 'food', 'Snack bar', zh: '小吃店');
    final entries = [
      a,
      _e('x', 'chain', 'Snack shop', zh: '小吃店'),
      _e('y', 'medical', 'Pharmacy', zh: '药店'),
      _e('z', 'transit', 'Exit', zh: '出口'),
      _e('w', 'info', 'Toilet', zh: '洗手间'),
    ];
    expect(QuizBuilder.build(answer: a, entries: entries, locale: 'en', nextInt: _first)!.optionIds,
        ['bunsik', 'x', 'y', 'z']);
    expect(QuizBuilder.build(answer: a, entries: entries, locale: 'zh-Hans', nextInt: _first)!.optionIds,
        ['bunsik', 'y', 'z', 'w']);
  });
}
