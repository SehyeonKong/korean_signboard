import '../common/rgb.dart';
import '../dictionary/category.dart';
import '../dictionary/image_asset.dart';
import '../dictionary/sign_entry.dart';
import '../trip/stop.dart';

enum IssueLevel { error, warning }

final class PackIssue {
  const PackIssue(this.level, this.where, this.message);

  final IssueLevel level;

  /// 예: "entry bunsik", "category food", "stop myeongdong"
  final String where;
  final String message;

  @override
  String toString() => '${level == IssueLevel.error ? '✗' : '!'} $where: $message';
}

/// 팩 의미 규칙(설계서 3.7). 빌드 도구가 쓰고, 앱도 내려받은 팩을 설치하기 전에 쓴다.
/// 원본 YAML 형식 검사는 content 도구가 먼저 한다.
abstract final class PackValidator {
  /// 카테고리 색 대비 하한(라이트 #FFFFFF, 다크 #1F2748 위, PRD FR-CAT-04).
  static const minContrast = 3.0;
  static const lightPaper = Rgb(0xFF, 0xFF, 0xFF);
  static const darkPaper = Rgb(0x1F, 0x27, 0x48);

  /// 허용 라이선스(설계서 3.7). NC·ND는 없다(상업 배포·변형 불가 → 앱에 못 넣음, AC-24).
  static const licenses = {
    'CC0-1.0', 'CC-BY-2.0', 'CC-BY-3.0', 'CC-BY-4.0', 'CC-BY-SA-2.0', 'CC-BY-SA-3.0', 'CC-BY-SA-4.0', 'PD', 'own', //
  };

  /// 정거장마다 지역 카드 수(FR-ROUTE-07). 사진이 없을 때 허용 범위는 PRD O-16에서 정한다 → 지금은 경고.
  static const localCardsPerStop = 3;

  static List<PackIssue> validate({
    required List<SignEntry> entries,
    required List<Category> categories,
    required List<Region> regions,
    required List<Stop> stops,
    required List<String> locales,
    Set<String>? imageIds,

    /// 팩 사진 메타데이터. 주면 라이선스·저작자 표시를 검사한다.
    List<ImageAsset>? images,
  }) {
    final out = <PackIssue>[];
    void err(String w, String m) => out.add(PackIssue(IssueLevel.error, w, m));
    void warn(String w, String m) => out.add(PackIssue(IssueLevel.warning, w, m));

    // ---- 카테고리 ----
    final catIds = <String>{};
    final catOrders = <int>{};
    for (final c in categories) {
      final w = 'category ${c.id}';
      if (!catIds.add(c.id)) err(w, "카테고리 id '${c.id}' 중복");
      if (!catOrders.add(c.order)) err(w, 'order ${c.order} 중복');
      for (final loc in locales) {
        if ((c.name[loc] ?? '').trim().isEmpty) err(w, '$loc 이름이 없다');
      }
      for (final (mode, color, paper) in [('light', c.light, lightPaper), ('dark', c.dark, darkPaper)]) {
        final ratio = color.contrast(paper);
        if (ratio < minContrast) {
          err(w, '$mode 색 ${color.hex}의 대비 ${ratio.toStringAsFixed(2)} < $minContrast (${paper.hex} 위)');
        }
      }
    }

    // ---- 정거장 ----
    final regionIds = {for (final r in regions) r.id};
    final stopIds = <String>{};
    final stopOrders = <int>{};
    for (final s in stops) {
      final w = 'stop ${s.id}';
      if (!stopIds.add(s.id)) err(w, "정거장 id '${s.id}' 중복");
      if (!stopOrders.add(s.order)) err(w, 'order ${s.order} 중복');
      if (!regionIds.contains(s.regionId)) err(w, "없는 지역 '${s.regionId}'");
      for (final loc in ['ko', ...locales]) {
        if ((s.name[loc] ?? '').trim().isEmpty) err(w, '$loc 이름이 없다');
      }
      if (s.illustration == null) warn(w, '그림이 없다(지역 기본 그림으로 대체)');
    }

    // ---- 항목 ----
    final entryIds = <String>{};
    for (final e in entries) {
      if (!entryIds.add(e.id)) err('entry ${e.id}', 'id 중복');
    }
    final perStop = <String, int>{};
    for (final e in entries) {
      final w = 'entry ${e.id}';
      for (final loc in locales) {
        if (!e.translations.containsKey(loc)) err(w, '$loc 번역이 없다');
      }
      if (!catIds.contains(e.categoryId)) err(w, "없는 카테고리 '${e.categoryId}'");
      for (final r in e.related) {
        if (r == e.id) {
          err(w, 'related에 자기 자신');
        } else if (!entryIds.contains(r)) {
          err(w, "related의 '$r'는 없는 항목");
        }
      }
      final stop = e.stopId;
      if (stop != null) {
        if (!stopIds.contains(stop)) {
          err(w, "없는 정거장 '$stop'");
        } else {
          perStop[stop] = (perStop[stop] ?? 0) + 1;
        }
      }
      if (imageIds != null) {
        for (final img in e.imageIds) {
          if (!imageIds.contains(img)) err(w, "사진 '$img'가 images에 없다");
        }
      }
    }
    // ---- 사진 ----
    for (final img in images ?? const <ImageAsset>[]) {
      final w = 'image ${img.id}';
      if (img.source == ImageSource.user) {
        err(w, '팩 사진에 user 출처는 못 쓴다');
        continue;
      }
      if (!licenses.contains(img.license)) err(w, "라이선스 '${img.license}'는 허용 목록에 없다");
      if ((img.source == ImageSource.cc || img.source == ImageSource.edited) && (img.attribution ?? '').trim().isEmpty) {
        err(w, '${img.source.name} 사진에 저작자 표시가 없다');
      }
      if (img.source == ImageSource.drawn) warn(w, '그린 간판(임시) — 실사진으로 바꿀 것');
      if (img.source == ImageSource.ai) warn(w, 'AI 생성 이미지(임시) — 실사진으로 바꿀 것');
      if (img.source == ImageSource.edited) warn(w, '간판 글자를 바꾼 실사진(임시) — 그 간판 실사진으로 바꿀 것');
    }
    for (final s in stops) {
      final n = perStop[s.id] ?? 0;
      if (n != localCardsPerStop) warn('stop ${s.id}', '지역 카드 $n장(기준 $localCardsPerStop장, PRD O-16)');
    }
    return out;
  }
}
