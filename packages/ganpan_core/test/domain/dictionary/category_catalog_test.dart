import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

Map<String, Object?> _cat(String id, int order, {String kind = 'place', bool essential = false}) => {
      'id': id,
      'order': order,
      'kind': kind,
      'essential': essential,
      'name': {'en': id.toUpperCase(), 'zh-Hans': '类$id'},
      'color': {'light': '#00A84D', 'dark': '#2EC16F'},
    };

void main() {
  test('categories.json을 읽는다(PRD 7.1b)', () {
    final catalog = CategoryCatalog.fromJson({
      'categories': [_cat('transit', 100, kind: 'sign', essential: true)],
    });
    final c = catalog.byId('transit')!;
    expect(c.kind, CategoryKind.sign);
    expect(c.essential, isTrue);
    expect(c.light, Rgb.fromHex('#00A84D'));
    expect(c.dark, Rgb.fromHex('#2EC16F'));
    expect(c.nameFor('zh-Hans-CN'), '类transit');
  });

  test('ordered는 order 오름차순(파일 순서와 무관)', () {
    final catalog = CategoryCatalog.fromJson({
      'categories': [_cat('food', 300), _cat('transit', 100), _cat('info', 200)],
    });
    expect(catalog.ordered.map((c) => c.id), ['transit', 'info', 'food']);
  });

  test('새 카테고리를 order 사이에 넣으면 그 자리에 나온다(AC-58)', () {
    final catalog = CategoryCatalog.fromJson({
      'categories': [_cat('food', 300), _cat('medical', 400), _cat('shopping', 350)],
    });
    expect(catalog.ordered.map((c) => c.id), ['food', 'shopping', 'medical']);
  });

  test('모르는 id는 byId가 null, resolve는 fallback(회색, place)', () {
    final catalog = CategoryCatalog.fromJson({'categories': [_cat('food', 300)]});
    expect(catalog.byId('nope'), isNull);
    final f = catalog.resolve('nope');
    expect(f, same(catalog.fallback));
    expect(f.kind, CategoryKind.place);
    expect(f.nameFor('en'), isNotEmpty);
  });

  test('id가 겹치면 앞의 것을 쓰고 죽지 않는다(검증은 PackValidator 몫)', () {
    final catalog = CategoryCatalog.fromJson({
      'categories': [_cat('food', 300), _cat('food', 900)],
    });
    expect(catalog.ordered, hasLength(1));
    expect(catalog.byId('food')!.order, 300);
  });

  test('이름 대체 순서: 없는 로케일은 en', () {
    final c = Category.fromJson(_cat('food', 300));
    expect(c.nameFor('fr'), 'FOOD');
  });

  test('kind가 틀리면 FormatException', () {
    expect(() => Category.fromJson(_cat('food', 300, kind: 'shop')), throwsFormatException);
  });
}
