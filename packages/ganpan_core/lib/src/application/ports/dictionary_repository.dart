import '../../domain/dictionary/category.dart';
import '../../domain/dictionary/image_asset.dart';
import '../../domain/dictionary/sign_entry.dart';
import '../../domain/trip/stop.dart';

/// 활성 콘텐츠 팩의 사전(설계서 4장). 팩을 메모리에 올려 둔다.
abstract interface class DictionaryRepository {
  /// 팩 순서(= 추가 순서) 그대로.
  Future<List<SignEntry>> all();
  Future<SignEntry?> byId(String id);
  Future<CategoryCatalog> categories();
  Future<StopCatalog> stops();
  Future<ImageAsset?> image(String id);

  /// 팩이 바뀌면 새 버전 번호를 낸다.
  Stream<int> packVersionChanges();
}
