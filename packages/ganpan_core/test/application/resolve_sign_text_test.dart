import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

import '../builders/builders.dart';
import '../fakes/fakes.dart';

final class _Counting implements MeaningResolver {
  _Counting(this._inner);

  final MeaningResolver _inner;
  final calls = <String>[];

  @override
  Future<Resolution?> resolve(String rawText) {
    calls.add(rawText);
    return _inner.resolve(rawText);
  }
}

void main() {
  late _Counting resolver;
  late ResolveSignText resolve;

  setUp(() {
    final dict = InMemoryDictionary(entries: [SignEntryBuilder().id('bunsik').keyword('분식').build()]);
    resolver = _Counting(LocalDictionaryResolver(dict));
    resolve = ResolveSignText(resolver);
  });

  test('같은 글자는 한 번만 풀이한다(FR-CAM-05)', () async {
    expect((await resolve('행복분식'))!.entry.id, 'bunsik');
    expect((await resolve('행복분식'))!.entry.id, 'bunsik');
    expect(resolver.calls, ['행복분식']);
  });

  test('공백·기호만 다르면 같은 글자로 본다', () async {
    await resolve('행복 분식');
    await resolve('행복분식!');
    expect(resolver.calls, hasLength(1));
  });

  test('못 찾은 결과(null)도 캐시한다', () async {
    expect(await resolve('세탁소'), isNull);
    expect(await resolve('세탁소'), isNull);
    expect(resolver.calls, ['세탁소']);
  });

  test('동시에 같은 글자를 물어도 한 번만 부른다', () async {
    final both = await Future.wait([resolve('행복분식'), resolve('행복분식')]);
    expect(both.map((r) => r!.entry.id), ['bunsik', 'bunsik']);
    expect(resolver.calls, hasLength(1));
  });

  test('200개를 넘으면 오래된 것부터 다시 부른다(LRU 200)', () async {
    for (var i = 0; i < 201; i++) {
      await resolve('가게$i');
    }
    await resolve('가게0');
    expect(resolver.calls.where((c) => c == '가게0'), hasLength(2));
  });

  test('clear하면(팩 교체) 다시 부른다', () async {
    await resolve('행복분식');
    resolve.clear();
    await resolve('행복분식');
    expect(resolver.calls, hasLength(2));
  });
}
