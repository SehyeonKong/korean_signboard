import '../common/json_read.dart';
import '../common/locale_pick.dart';

final class Region {
  const Region({required this.id, required this.order, required this.name});

  factory Region.fromJson(Map<String, Object?> json) {
    final j = JsonRead(json);
    return Region(id: j.req('id'), order: j.req('order'), name: j.localized('name'));
  }

  final String id;
  final int order;
  final Map<String, String> name;

  String nameFor(String tag) => pickByLocale(name, tag) ?? id;
}

/// 정거장(PRD 7.1a). 진행은 id로 저장하고, order는 100 간격이라 사이에 끼워 넣을 수 있다.
final class Stop {
  const Stop({
    required this.id,
    required this.order,
    required this.regionId,
    required this.name,
    this.tag = const {},
    this.blurb = const {},
    this.city = const {},
    this.illustration,
    this.addedInPack = 1,
  });

  factory Stop.fromJson(Map<String, Object?> json) {
    final j = JsonRead(json);
    Map<String, String> loc(String k) => json[k] == null ? const {} : j.localized(k);
    return Stop(
      id: j.req('id'),
      order: j.req('order'),
      regionId: j.req('region'),
      name: j.localized('name'),
      tag: loc('tag'),
      blurb: loc('blurb'),
      city: loc('city'),
      illustration: j.opt('illustration'),
      addedInPack: j.opt<int>('addedInPack') ?? 1,
    );
  }

  final String id;
  final int order;
  final String regionId;

  /// ko·en·zh-Hans 이름.
  final Map<String, String> name;
  final Map<String, String> tag;
  final Map<String, String> blurb;
  final Map<String, String> city;

  /// 팩 상대 경로의 선화 그림. 없으면 지역 기본 그림(FR-ROUTE-14).
  final String? illustration;
  final int addedInPack;

  String nameFor(String tag) => pickByLocale(name, tag) ?? id;
}

/// 활성 팩의 stops.json. 팩이 바뀔 때마다 새로 만든다.
final class StopCatalog {
  StopCatalog({required List<Region> regions, required List<Stop> stops})
      : regions = List<Region>.unmodifiable(List<Region>.of(regions)..sort((a, b) => a.order.compareTo(b.order))),
        ordered = List<Stop>.unmodifiable(_dedupe(stops)
          ..sort((a, b) => a.order != b.order ? a.order.compareTo(b.order) : a.id.compareTo(b.id))) {
    for (final (i, s) in ordered.indexed) {
      _byId[s.id] = s;
      _index[s.id] = i;
    }
  }

  factory StopCatalog.fromJson(Map<String, Object?> json) {
    List<Map<String, Object?>> list(String k) {
      final v = json[k];
      if (v is! List) throw FormatException("'$k'는 목록이어야 한다", json);
      return [for (final e in v) e is Map ? e.cast<String, Object?>() : throw FormatException('$k 항목은 객체여야 한다', e)];
    }

    return StopCatalog(
      regions: list('regions').map(Region.fromJson).toList(),
      stops: list('stops').map(Stop.fromJson).toList(),
    );
  }

  static List<Stop> _dedupe(List<Stop> stops) {
    final seen = <String>{};
    return [for (final s in stops) if (seen.add(s.id)) s];
  }

  final List<Region> regions;

  /// order 오름차순(동점이면 id).
  final List<Stop> ordered;
  final Map<String, Stop> _byId = {};
  final Map<String, int> _index = {};

  bool get isEmpty => ordered.isEmpty;
  List<String> get ids => [for (final s in ordered) s.id];

  Stop? byId(String id) => _byId[id];

  /// 표시 번호(Stop 01, 02 …) = 정렬 위치 + 1.
  int? displayNo(String id) => _index[id] == null ? null : _index[id]! + 1;

  /// order가 더 큰 첫 정거장.
  Stop? after(int order) {
    for (final s in ordered) {
      if (s.order > order) return s;
    }
    return null;
  }

  Region? regionOf(Stop s) {
    for (final r in regions) {
      if (r.id == s.regionId) return r;
    }
    return null;
  }
}
