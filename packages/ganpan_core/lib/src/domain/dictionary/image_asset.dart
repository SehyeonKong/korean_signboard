import '../common/json_read.dart';

/// cc = Commons 등 CC 사진, own = 운영자가 찍은 사진, user = 앱 사용자 사진(기기 안),
/// drawn = 실사진을 구하기 전 임시 그린 간판(PRD 9.2 v0.11, 나중에 own·cc로 바꾼다).
/// ai = 생성형 AI(Gemini)로 만든 임시 간판 이미지(v1.0.1, 실사진으로 바꿀 때까지).
enum ImageSource { cc, own, user, drawn, ai, edited }

/// 0~1로 정규화한 사각형(사진의 키워드 위치, 카메라 줄의 외접 사각형).
final class NormRect {
  const NormRect({required this.x, required this.y, required this.w, required this.h});

  factory NormRect.fromJson(Map<String, Object?> json) {
    final j = JsonRead(json);
    final r = NormRect(
      x: j.req<num>('x').toDouble(),
      y: j.req<num>('y').toDouble(),
      w: j.req<num>('w').toDouble(),
      h: j.req<num>('h').toDouble(),
    );
    const eps = 1e-9;
    if (r.x < 0 || r.y < 0 || r.w <= 0 || r.h <= 0 || r.x + r.w > 1 + eps || r.y + r.h > 1 + eps) {
      throw FormatException('keywordBox는 0~1 안에 있어야 한다', json);
    }
    return r;
  }

  final double x;
  final double y;
  final double w;
  final double h;

  double get right => x + w;
  double get bottom => y + h;

  Map<String, Object?> toJson() => {'x': x, 'y': y, 'w': w, 'h': h};

  @override
  bool operator ==(Object other) => other is NormRect && other.x == x && other.y == y && other.w == w && other.h == h;

  @override
  int get hashCode => Object.hash(x, y, w, h);

  @override
  String toString() => 'NormRect($x, $y, $w, $h)';
}

/// PRD 7.2. 사용자 사진은 source = user이고 license·author·sourceUrl이 없다.
final class ImageAsset {
  const ImageAsset({
    required this.id,
    required this.source,
    this.license,
    this.author,
    this.sourceUrl,
    this.attribution,
    this.keywordBox,
    required this.path,
  });

  factory ImageAsset.fromJson(Map<String, Object?> json) {
    final j = JsonRead(json);
    final box = j.optObj('keywordBox');
    return ImageAsset(
      id: j.req('id'),
      source: j.enumOf('source', ImageSource.values),
      license: j.opt('license'),
      author: j.opt('author'),
      sourceUrl: j.opt('sourceUrl'),
      attribution: j.opt('attribution'),
      keywordBox: box == null ? null : NormRect.fromJson(box),
      path: j.req('path'),
    );
  }

  final String id;
  final ImageSource source;
  final String? license;
  final String? author;
  final String? sourceUrl;
  final String? attribution;
  final NormRect? keywordBox;

  /// 팩 상대 경로 또는 앱 내부 경로.
  final String path;

  Map<String, Object?> toJson() => {
        'id': id,
        'source': source.name,
        'license': license,
        'author': author,
        'sourceUrl': sourceUrl,
        'attribution': attribution,
        'keywordBox': keywordBox?.toJson(),
        'path': path,
      };
}
