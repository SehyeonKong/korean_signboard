import '../common/json_read.dart';
import '../common/locale_pick.dart';
import '../common/rgb.dart';

/// 카드 앞면 질문을 정한다(place = "어떤 곳?", sign = "무슨 뜻?").
enum CategoryKind { place, sign }

/// 카테고리는 팩 데이터다(PRD FR-CAT). 코드에 목록을 고정하지 않는다.
final class Category {
  const Category({
    required this.id,
    required this.order,
    required this.name,
    required this.kind,
    required this.essential,
    required this.light,
    required this.dark,
    this.brand = false,
  });

  factory Category.fromJson(Map<String, Object?> json) {
    final j = JsonRead(json);
    final color = JsonRead(j.obj('color'));
    return Category(
      id: j.req('id'),
      order: j.req('order'),
      name: j.localized('name'),
      kind: j.enumOf('kind', CategoryKind.values),
      essential: j.opt<bool>('essential') ?? false,
      brand: j.opt<bool>('brand') ?? false,
      light: Rgb.fromHex(color.req('light')),
      dark: Rgb.fromHex(color.req('dark')),
    );
  }

  final String id;

  /// 정렬 기준(100 간격, 사이에 끼워 넣기 가능).
  final int order;
  final Map<String, String> name;
  final CategoryKind kind;

  /// Travel essentials 범위에 들어가는지.
  final bool essential;

  /// 이 카테고리 항목은 상표(GS25·한솥…)다. 뜻(label)은 '어떤 곳'이라 낱말 뜻으로 오해하지 않게
  /// 카드·판에 BRAND로 표시한다(사용자 결정 2026-10-27).
  final bool brand;
  final Rgb light;
  final Rgb dark;

  String nameFor(String localeTag) => pickByLocale(name, localeTag) ?? id;
}

/// 활성 팩의 categories.json.
final class CategoryCatalog {
  CategoryCatalog(Iterable<Category> categories) {
    for (final c in categories) {
      _byId.putIfAbsent(c.id, () => c); // 겹치면 앞의 것. 검증은 PackValidator가 막는다
    }
    ordered = List.unmodifiable(_byId.values.toList()
      ..sort((a, b) => a.order != b.order ? a.order.compareTo(b.order) : a.id.compareTo(b.id)));
  }

  factory CategoryCatalog.fromJson(Map<String, Object?> json) {
    final list = json['categories'];
    if (list is! List) throw FormatException("'categories'는 목록이어야 한다", json);
    return CategoryCatalog(list.map((e) => e is Map
        ? Category.fromJson(e.cast<String, Object?>())
        : throw FormatException('카테고리 항목은 객체여야 한다', e)));
  }

  final Map<String, Category> _byId = {};

  /// order 오름차순.
  late final List<Category> ordered;

  Category? byId(String id) => _byId[id];

  /// 알 수 없는 id에도 앱이 죽지 않게 fallback을 돌려준다.
  Category resolve(String id) => _byId[id] ?? fallback;

  /// 알 수 없는 id용 회색 카테고리.
  Category get fallback => _fallback;

  static final Category _fallback = Category(
    id: '_unknown',
    order: 1 << 30,
    name: const {'en': 'Other', 'zh-Hans': '其他'},
    kind: CategoryKind.place,
    essential: false,
    light: Rgb.fromHex('#5D6B85'),
    dark: Rgb.fromHex('#A9B2CE'),
  );
}
