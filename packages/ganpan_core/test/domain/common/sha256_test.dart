import 'dart:convert';

import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

void main() {
  // FIPS 180-4 예제와 경계(55·56·64바이트: 패딩 블록이 하나 더 생기는 자리)
  final cases = {
    '': 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
    'abc': 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    'abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq':
        '248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1',
    'a' * 55: '9f4390f8d30c2dd92ec9f095b65e2b9ae9b0a925a5258e241c9f1e910f734318',
    'a' * 56: 'b35439a4ac6f0948b6d6f9e3c6af0f5f590ce20f1bde7090ef7970686ec6738a',
    'a' * 64: 'ffe054fe7ae0cb6dc65c3af9b61d5209f439851db43d0ba5997337df154668eb',
  };
  for (final MapEntry(:key, :value) in cases.entries) {
    test('${key.length}바이트', () => expect(Sha256.hex(utf8.encode(key)), value));
  }
  test('한글 UTF-8', () {
    expect(Sha256.hex(utf8.encode('분식')), hasLength(64));
    expect(Sha256.hex(utf8.encode('분식')), isNot(Sha256.hex(utf8.encode('분식 '))));
  });
  test('100만 바이트(여러 블록)', () {
    expect(Sha256.hex(List.filled(1000000, 0x61)),
        'cdc76e5c9914fb9281a1c7e284d73e67f1809a48a497200e046d39ccc7112cd0');
  });
}
