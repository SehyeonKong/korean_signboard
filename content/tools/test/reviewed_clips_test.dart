import 'package:ganpan_content/ganpan_content.dart';
import 'package:test/test.dart';

void main() {
  test('출시 빌드는 검수한 .m4a만', () {
    VoiceRecord r(bool ok) => VoiceRecord(key: 'k', chars: 1, generatedAt: '2026-10-26T00:00:00Z', reviewed: ok);
    final files = {'a_kw.m4a', 'a_ko.m4a', 'b_kw.m4a', 'index.json'};
    expect(reviewedClips(files, {'a_kw.m4a': r(true), 'a_ko.m4a': r(false)}), {'a_kw.m4a'});
  });
}
