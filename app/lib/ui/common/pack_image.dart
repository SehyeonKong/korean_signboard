import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ganpan_core/ganpan_core.dart';

/// 팩 사진 위치(asset 키 또는 내려받은 파일 경로) → ImageProvider.
ImageProvider packImage(String location) =>
    location.startsWith('assets/') ? AssetImage(location) : FileImage(File(location)) as ImageProvider;

/// 팩 사진이든 사용자 사진이든 ImageAsset → ImageProvider. 사용자 사진은 [store]에서 읽는다.
ImageProvider photoImage(ImageAsset a, ImageStore store) =>
    a.source == ImageSource.user ? StoreImage(store, a.id) : packImage(a.path);

/// ImageStore에 든 사용자 사진(백업·로컬 폴더 어디에 있든 id로 읽는다).
@immutable
final class StoreImage extends ImageProvider<StoreImage> {
  const StoreImage(this.store, this.id);

  final ImageStore store;
  final String id;

  @override
  Future<StoreImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(StoreImage key, ImageDecoderCallback decode) =>
      MultiFrameImageStreamCompleter(codec: _load(decode), scale: 1);

  Future<ui.Codec> _load(ImageDecoderCallback decode) async {
    final bytes = await store.read(id);
    if (bytes == null) throw StateError('user photo $id missing');
    return decode(await ui.ImmutableBuffer.fromUint8List(bytes));
  }

  @override
  bool operator ==(Object other) => other is StoreImage && other.id == id && identical(other.store, store);

  @override
  int get hashCode => Object.hash(id, store);
}
