import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 팩 파일 읽기. 내장 팩(assets)과 내려받은 팩(파일, M3)이 같은 모양을 쓴다.
abstract interface class PackReader {
  /// 없으면 null.
  Future<String?> readText(String path);

  /// 화면에서 쓸 위치(asset 키 또는 파일 경로).
  String locate(String path);
}

/// 앱에 들어 있는 팩(`assets/pack/`, 설계서 6.5).
final class BundledPackReader implements PackReader {
  BundledPackReader({AssetBundle? bundle, this.root = 'assets/pack'}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final String root;

  @override
  Future<String?> readText(String path) async {
    try {
      return await _bundle.loadString('$root/$path', cache: false);
    } on FlutterError {
      return null; // 없는 asset
    }
  }

  @override
  String locate(String path) => '$root/$path';
}
