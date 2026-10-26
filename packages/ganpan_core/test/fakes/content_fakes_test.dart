import 'dart:convert';
import 'dart:typed_data';

import '../contracts/pack_store_contract.dart';
import 'content_fakes.dart';

void main() {
  Uint8List b(String s) => Uint8List.fromList(utf8.encode(s));
  packStoreContract(
      'InMemoryPackStore', () async => InMemoryPackStore(bundled: {'entries.json': b('E0'), 'images/a.webp': b('A0')}));
}
