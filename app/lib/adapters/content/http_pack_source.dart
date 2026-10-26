import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ganpan_core/ganpan_core.dart';

/// Cloudflare 정적 자산의 콘텐츠 팩(설계서 6.5·11.1). `<base>/packs/manifest.json`, `<base>/packs/v{n}/…`.
/// 기본 주소는 빌드 설정 `--dart-define=PACK_BASE_URL=…`.
final class HttpContentPackSource implements ContentPackSource {
  HttpContentPackSource(this.baseUrl, {HttpClient? client, this.timeout = const Duration(seconds: 30)})
      : _client = client ?? (HttpClient()..connectionTimeout = const Duration(seconds: 15));

  static const configuredBaseUrl = String.fromEnvironment('PACK_BASE_URL');

  final String baseUrl;
  final Duration timeout;
  final HttpClient _client;

  Uri _uri(String path) => Uri.parse('${baseUrl.replaceAll(RegExp(r'/+$'), '')}/packs/$path');

  Future<Uint8List> _get(String path) async {
    final req = await _client.getUrl(_uri(path)).timeout(timeout);
    final res = await req.close().timeout(timeout);
    if (res.statusCode != HttpStatus.ok) {
      await res.drain<void>();
      throw HttpException('HTTP ${res.statusCode}', uri: _uri(path));
    }
    final b = BytesBuilder(copy: false);
    await res.timeout(timeout).forEach(b.add);
    return b.takeBytes();
  }

  @override
  Future<PackManifest> fetchManifest() async =>
      PackManifest.parse(jsonDecode(utf8.decode(await _get('manifest.json'))) as Map<String, Object?>);

  @override
  Future<Uint8List> fetchFile(String path) => _get(path);
}
