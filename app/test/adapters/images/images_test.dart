import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/adapters/images/cropper.dart';
import 'package:ganpan/adapters/images/file_image_store.dart';
import 'package:ganpan_core/ganpan_core.dart';
import 'package:image/image.dart' as img;

final class _Ids implements IdGenerator {
  int n = 0;
  @override
  String newId() => 'u${++n}';
}

/// 왼쪽 절반 Y=40(어두움), 오른쪽 절반 Y=220(밝음), 색차 중립.
Nv21Image _frame(int w, int h) {
  final b = Uint8List(w * h * 3 ~/ 2);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      b[y * w + x] = x < w ~/ 2 ? 40 : 220;
    }
  }
  b.fillRange(w * h, b.length, 128);
  return Nv21Image(b, w, h);
}

void main() {
  group('Cropper', () {
    test('회전 0: 크롭 크기·JPEG·밝기 위치', () async {
      final photo = await Cropper.crop(_frame(400, 200), 0, const NormRect(x: .4, y: .4, w: .2, h: .2));
      final im = img.decodeJpg(photo.jpeg)!;
      // 상자 80×40 px, 여백 16 → 112×72
      expect((im.width, im.height), (112, 72));
      expect(im.getPixel(5, 36).luminance, lessThan(80));
      expect(im.getPixel(106, 36).luminance, greaterThan(180));
      expect(photo.keywordBox.x, closeTo(16 / 112, 1e-9));
    });

    test('회전 90: 세운 좌표 기준으로 자른다(세운 이미지는 세로 200×400)', () async {
      // 원본 왼쪽(어두움) = 세운 이미지 아래쪽. 90° 시계 방향: 원본 (x, y) → 세운 (H − y, x)
      final photo = await Cropper.crop(_frame(400, 200), 90, const NormRect(x: 0, y: 0, w: 1, h: 1));
      final im = img.decodeJpg(photo.jpeg)!;
      expect((im.width, im.height), (200, 400));
      expect(im.getPixel(100, 20).luminance, lessThan(80));
      expect(im.getPixel(100, 380).luminance, greaterThan(180));
    });

    test('1024 넘으면 줄인다, JPEG 120KB 이하', () async {
      final photo = await Cropper.crop(_frame(1920, 1080), 0, const NormRect(x: 0, y: 0, w: 1, h: 1));
      final im = img.decodeJpg(photo.jpeg)!;
      expect(im.width, 1024);
      expect(photo.jpeg.length, lessThan(120 * 1024));
    });
  });

  group('FileImageStore', () {
    late Directory root;
    late FileImageStore store;
    setUp(() async {
      root = await Directory.systemTemp.createTemp('ganpan_img');
      store = FileImageStore(() async => root, _Ids());
    });
    tearDown(() => root.delete(recursive: true));

    test('저장 → 읽기 → 목록(백업) → 로컬로 옮기기 → 삭제', () async {
      final a = await store.saveUserCrop(Uint8List.fromList([1, 2, 3]));
      final b = await store.saveUserCrop(Uint8List.fromList([4, 5]));
      expect((a.id, a.source, a.path), ('u1', ImageSource.user, 'user_images/u1.jpg'));
      expect(await store.read('u1'), [1, 2, 3]);
      expect(File('${root.path}/backup/u1.jpg').existsSync(), isTrue);

      final before = {for (final f in await store.userFiles()) f.id: f};
      expect(before['u2']!.sizeBytes, 2);
      expect(before.values.every((f) => f.inBackup), isTrue);

      await store.moveToLocal(['u1', 'nope']);
      final after = {for (final f in await store.userFiles()) f.id: f};
      expect(after['u1']!.inBackup, isFalse);
      expect(after['u1']!.addedAt, before['u1']!.addedAt);
      expect(await store.read('u1'), [1, 2, 3]);

      await store.delete('u1');
      await store.delete(b.id);
      expect(await store.userFiles(), isEmpty);
      expect(await store.read('u1'), isNull);
    });
  });
}
