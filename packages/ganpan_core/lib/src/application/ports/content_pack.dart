import 'dart:typed_data';

import '../../domain/content/pack_manifest.dart';

enum NetworkKind { none, wifi, cellular }

/// 지금 연결 종류(데이터 절약, FR-CONTENT-05).
abstract interface class NetworkStatus {
  Future<NetworkKind> current();
}

/// 원격 팩(설계서 6.5, Cloudflare 정적 자산). 네트워크 오류는 예외로 던진다.
abstract interface class ContentPackSource {
  Future<PackManifest> fetchManifest();

  /// manifest의 경로(`v3/…`) 그대로.
  Future<Uint8List> fetchFile(String path);
}

/// 설치된 팩(설계서 6.5). 버전 0 = 앱에 든 내장 팩.
abstract interface class PackStore {
  Future<int> activeVersion();

  /// 활성 팩(없으면 내장 팩)에 이 상대 경로의 파일이 이 해시로 있는지.
  Future<bool> has(String relPath, String sha256);

  /// 활성 팩(없으면 내장 팩)의 파일. 없으면 null.
  Future<Uint8List?> read(String relPath);

  /// [m] 버전을 원자적으로 활성화한다. [files](상대 경로 → 바이트)를 새로 쓰고, manifest의 나머지 파일 중
  /// 이미 가진 것(has)은 이어받는다. 못 가진 파일은 비워 둔다(데이터 절약으로 미룬 사진 → 다음에 채움).
  Future<void> install(PackManifest m, Map<String, Uint8List> files);

  /// 활성 팩을 버리고 내장 팩으로(손상 시).
  Future<void> rollbackToBundled();

  Future<DateTime?> lastChecked();
  Future<void> setLastChecked(DateTime at);
}
