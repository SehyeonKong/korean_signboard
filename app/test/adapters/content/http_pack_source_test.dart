import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/adapters/content/http_pack_source.dart';
import 'package:ganpan_core/ganpan_core.dart';

void main() {
  late HttpServer server;
  final hits = <String>[];
  setUp(() async {
    hits.clear();
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) {
      hits.add(req.uri.path);
      final body = switch (req.uri.path) {
        '/packs/manifest.json' => jsonEncode({
            'packId': 'core',
            'version': 2,
            'minAppVersion': '1.0.0',
            'locales': ['en'],
            'files': [
              {'path': 'v2/entries.json', 'sha256': Sha256.hex(utf8.encode('{}')), 'bytes': 2},
            ],
          }),
        '/packs/v2/entries.json' => '{}',
        _ => null,
      };
      req.response.statusCode = body == null ? 404 : 200;
      if (body != null) req.response.write(body);
      req.response.close();
    });
  });
  tearDown(() => server.close(force: true));

  test('manifest와 파일을 <base>/packs/ 아래에서 받는다(끝 / 무시)', () async {
    final src = HttpContentPackSource('http://127.0.0.1:${server.port}/');
    final m = await src.fetchManifest();
    expect(m.version, 2);
    expect(utf8.decode(await src.fetchFile('v2/entries.json')), '{}');
    expect(hits, ['/packs/manifest.json', '/packs/v2/entries.json']);
  });

  test('404는 HttpException', () async {
    final src = HttpContentPackSource('http://127.0.0.1:${server.port}');
    await expectLater(src.fetchFile('v2/nope.json'), throwsA(isA<HttpException>()));
  });
}
