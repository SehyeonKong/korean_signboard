import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

import '../builders/builders.dart';
import '../fakes/fakes.dart';

final class _Fixed implements MeaningResolver {
  _Fixed(this.result);

  final Resolution? result;
  int calls = 0;

  @override
  Future<Resolution?> resolve(String rawText) async {
    calls++;
    return result;
  }
}

void main() {
  group('LocalDictionaryResolver', () {
    test('사전으로 풀이한다(source = dictionary)', () async {
      final dict = InMemoryDictionary(entries: [SignEntryBuilder().id('bunsik').keyword('분식').build()]);
      final r = (await LocalDictionaryResolver(dict).resolve('행복분식'))!;
      expect(r.entry.id, 'bunsik');
      expect(r.match.kind, MatchKind.partial);
      expect(r.source, ResolutionSource.dictionary);
    });

    test('없으면 null', () async {
      final dict = InMemoryDictionary(entries: [SignEntryBuilder().id('bunsik').keyword('분식').build()]);
      expect(await LocalDictionaryResolver(dict).resolve('세탁소'), isNull);
    });

    test('팩이 바뀌면 매처를 다시 만든다', () async {
      final dict = InMemoryDictionary(entries: [SignEntryBuilder().id('bunsik').keyword('분식').build()]);
      final resolver = LocalDictionaryResolver(dict);
      expect(await resolver.resolve('세탁소'), isNull);
      dict.replace(entries: [SignEntryBuilder().id('setakso').keyword('세탁소').build()]);
      await Future<void>.delayed(Duration.zero);
      expect((await resolver.resolve('세탁소'))!.entry.id, 'setakso');
    });
  });

  group('ResolverChain', () {
    final hit = Resolution(
      entry: SignEntryBuilder().build(),
      match: MatchResult(entry: SignEntryBuilder().build(), kind: MatchKind.exact, matchedText: '분식', span: (0, 2)),
      source: ResolutionSource.dictionary,
    );

    test('앞에서부터 처음 나온 결과를 쓴다', () async {
      final a = _Fixed(null), b = _Fixed(hit), c = _Fixed(hit);
      expect(await ResolverChain([a, b, c]).resolve('x'), same(hit));
      expect((a.calls, b.calls, c.calls), (1, 1, 0));
    });

    test('모두 null이면 null', () async {
      expect(await ResolverChain([_Fixed(null)]).resolve('x'), isNull);
    });
  });
}
