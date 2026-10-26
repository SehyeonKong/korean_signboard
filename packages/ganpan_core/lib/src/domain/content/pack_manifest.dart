import '../common/json_read.dart';

/// manifest의 파일 하나(PRD 7.4). [path]는 `v{version}/…`.
final class PackFile {
  const PackFile({required this.path, required this.sha256, required this.bytes});

  final String path;
  final String sha256;
  final int bytes;

  @override
  bool operator ==(Object other) =>
      other is PackFile && other.path == path && other.sha256 == sha256 && other.bytes == bytes;

  @override
  int get hashCode => Object.hash(path, sha256, bytes);
}

/// 콘텐츠 팩 manifest(PRD 7.4, 설계서 3.7). [parse]가 형식과 경로를 검증한다.
final class PackManifest {
  const PackManifest({
    required this.packId,
    required this.version,
    required this.minAppVersion,
    required this.locales,
    required this.files,
    this.publishedAt,
  });

  /// 형식이 틀리면 FormatException. 경로는 `v{version}/`로 시작하고 `..`·절대 경로·역슬래시·빈 칸을 막는다
  /// (내려받은 파일이 팩 디렉터리 밖에 쓰이지 않게).
  factory PackManifest.parse(Map<String, Object?> json) {
    final j = JsonRead(json);
    final version = j.req<num>('version');
    if (version is! int || version <= 0) throw FormatException('version은 1 이상의 정수', json);
    final min = j.req<String>('minAppVersion');
    if (!_semver.hasMatch(min)) throw FormatException("minAppVersion '$min'은 x.y.z 형식이 아니다", json);
    final packId = j.req<String>('packId');
    if (!_segment.hasMatch(packId)) throw FormatException("packId '$packId'", json);
    final locales = [for (final l in (json['locales'] as List<Object?>?) ?? const []) l as String];
    final rawFiles = json['files'];
    if (rawFiles is! List || rawFiles.isEmpty) throw FormatException('files가 비었다', json);
    final seen = <String>{};
    final files = <PackFile>[];
    for (final raw in rawFiles) {
      if (raw is! Map<String, Object?>) throw FormatException('files 항목 형식', raw);
      final f = JsonRead(raw);
      final path = f.req<String>('path');
      final sha = f.req<String>('sha256');
      final bytes = f.req<num>('bytes');
      _checkPath(path, version);
      if (!_sha.hasMatch(sha)) throw FormatException("$path: sha256 '$sha'", raw);
      if (bytes is! int || bytes < 0) throw FormatException('$path: bytes', raw);
      if (!seen.add(path)) throw FormatException('$path 중복', raw);
      files.add(PackFile(path: path, sha256: sha, bytes: bytes));
    }
    if (!seen.contains('v$version/entries.json')) throw FormatException('v$version/entries.json이 없다', json);
    final published = json['publishedAt'];
    return PackManifest(
      packId: packId,
      version: version,
      minAppVersion: min,
      locales: locales,
      files: files,
      publishedAt: published is String ? DateTime.tryParse(published)?.toUtc() : null,
    );
  }

  static void _checkPath(String path, int version) {
    if (path.contains('\\') || path.startsWith('/') || path.contains('\u0000')) {
      throw FormatException('경로 형식이 틀렸다: $path');
    }
    final parts = path.split('/');
    if (parts.length < 2 || parts.first != 'v$version') throw FormatException('v$version/로 시작해야 한다: $path');
    for (final p in parts.skip(1)) {
      if (p == '.' || p == '..' || !_segment.hasMatch(p)) throw FormatException('경로 조각이 틀렸다: $path');
    }
  }

  static final _sha = RegExp(r'^[0-9a-f]{64}$');
  static final _semver = RegExp(r'^\d+\.\d+\.\d+$');
  static final _segment = RegExp(r'^[A-Za-z0-9_][A-Za-z0-9._-]*$');

  final String packId;
  final int version;
  final String minAppVersion;
  final List<String> locales;
  final List<PackFile> files;
  final DateTime? publishedAt;

  /// 팩 안 상대 경로(`v3/images/a.webp` → `images/a.webp`).
  String relative(PackFile f) => f.path.substring('v$version/'.length);

  /// 사진·음성처럼 데이터 절약 중엔 Wi-Fi에서만 받는 파일(FR-CONTENT-05).
  static bool isMedia(String relPath) => relPath.startsWith('images/') || relPath.startsWith('audio/');
}

/// x.y.z 비교. a < b면 음수.
int compareSemver(String a, String b) {
  final pa = a.split('.').map(int.parse).toList(), pb = b.split('.').map(int.parse).toList();
  for (var i = 0; i < 3; i++) {
    if (pa[i] != pb[i]) return pa[i].compareTo(pb[i]);
  }
  return 0;
}
