import 'dart:typed_data';

import '../../domain/deck/deck_records.dart';
import '../../domain/dictionary/image_asset.dart';

/// 사용자 사진 파일 저장소(설계서 4장). 메타데이터(ImageAsset)는 StudyRepository가 들고,
/// 여기는 바이트만 맡는다. 파일은 백업 폴더와 로컬 폴더로 나뉜다(설계서 3.8).
abstract interface class ImageStore {
  /// 새 사진을 백업 폴더에 저장하고 `source = user`인 ImageAsset을 돌려준다.
  Future<ImageAsset> saveUserCrop(Uint8List jpegBytes);

  /// 사진 바이트. 없으면 null.
  Future<Uint8List?> read(String id);
  Future<List<StoredFile>> userFiles();
  Future<void> moveToLocal(List<String> ids);
  Future<void> delete(String id);
}
