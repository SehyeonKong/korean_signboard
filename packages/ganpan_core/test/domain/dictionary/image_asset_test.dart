import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

void main() {
  test('PRD 7.2 예시를 읽는다', () {
    final a = ImageAsset.fromJson({
      'id': 'img_bunsik_01',
      'source': 'cc',
      'license': 'CC-BY-SA-4.0',
      'author': 'Jane Doe',
      'sourceUrl': 'https://commons.wikimedia.org/wiki/File:x.jpg',
      'attribution': 'Photo by Jane Doe, CC BY-SA 4.0',
      'keywordBox': {'x': 0.42, 'y': 0.18, 'w': 0.30, 'h': 0.12},
      'path': 'images/img_bunsik_01.webp',
    });
    expect(a.source, ImageSource.cc);
    expect(a.license, 'CC-BY-SA-4.0');
    expect(a.keywordBox, const NormRect(x: 0.42, y: 0.18, w: 0.30, h: 0.12));
    expect(ImageAsset.fromJson(a.toJson()).toJson(), a.toJson());
  });

  test('사용자 사진은 라이선스·저자 없이', () {
    final a = ImageAsset.fromJson({'id': 'u1', 'source': 'user', 'path': 'user/u1.jpg'});
    expect(a.source, ImageSource.user);
    expect(a.license, isNull);
    expect(a.keywordBox, isNull);
  });

  test('keywordBox가 0~1 밖이면 FormatException', () {
    expect(
      () => ImageAsset.fromJson({
        'id': 'x',
        'source': 'own',
        'path': 'images/x.webp',
        'keywordBox': {'x': 0.9, 'y': 0.1, 'w': 0.2, 'h': 0.1},
      }),
      throwsFormatException,
    );
  });
}
