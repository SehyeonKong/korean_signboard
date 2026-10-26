import 'dart:typed_data';

import 'package:ganpan_content/ganpan_content.dart';
import 'package:test/test.dart';

import '../../../packages/ganpan_core/test/builders/builders.dart';

const cfg = VoiceConfig(
  provider: 'typecast',
  voiceId: 'tc_x',
  model: 'ssfm-v30',
  tempo: 0.9,
  targetLufs: -16,
  keywordPreset: 'normal',
  sentenceContext: '가게에서',
);

final class FakeSynth implements SpeechSynth {
  final seen = <String>[];
  String? failOn;

  @override
  Future<Uint8List> synth(VoiceJob job) async {
    if (job.text == failOn) throw StateError('quota');
    seen.add(job.text);
    return Uint8List.fromList([1, 2, 3]);
  }
}

final class FakeEncoder implements AudioEncoder {
  @override
  Future<Uint8List> toM4a(Uint8List wav) async => Uint8List.fromList([...wav, 9]);
}

void main() {
  final entries = [
    SignEntryBuilder().id('bunsik').keyword('분식').build(), // sentenceKo: 분식 어디예요?
    SignEntryBuilder().id('gs25').keyword('GS25').build(),
  ];

  test('키는 설정·종류·정규화한 글자로 정해진다', () {
    expect(cfg.key(VoiceKind.keyword, ' 분식  '), cfg.key(VoiceKind.keyword, '분식'));
    expect(cfg.key(VoiceKind.keyword, '분식'), isNot(cfg.key(VoiceKind.sentence, '분식')));
  });

  test('기록이 없거나 키가 바뀌었거나 파일이 없으면 만든다', () {
    expect(planVoice(cfg, entries, const {}, const {}).map((j) => j.file),
        ['bunsik_kw.m4a', 'bunsik_ko.m4a', 'gs25_kw.m4a', 'gs25_ko.m4a']);

    final index = {
      'bunsik_kw.m4a': VoiceRecord(key: cfg.key(VoiceKind.keyword, '분식'), chars: 2, generatedAt: 't', reviewed: true),
      'bunsik_ko.m4a': const VoiceRecord(key: 'old', chars: 7, generatedAt: 't', reviewed: true),
      'gs25_kw.m4a': VoiceRecord(key: cfg.key(VoiceKind.keyword, 'GS25'), chars: 4, generatedAt: 't', reviewed: true),
    };
    final files = {'bunsik_kw.m4a', 'bunsik_ko.m4a'};
    expect(planVoice(cfg, entries, index, files).map((j) => j.file), ['bunsik_ko.m4a', 'gs25_kw.m4a', 'gs25_ko.m4a']);
  });

  test('speechText가 있으면 키워드 대신 그것을 읽는다', () {
    final e = SignEntryBuilder().id('gs25').keyword('GS25').speechText('지에스 이십오').build();
    expect(planVoice(cfg, [e], const {}, const {}).first.text, '지에스 이십오');
  });

  test('실행: 합성 → 변환 → 쓰기 → 기록(reviewed=false). 실패하면 거기서 멈춘다', () async {
    final synth = FakeSynth()..failOn = 'GS25';
    final written = <String, Uint8List>{};
    final records = <String, VoiceRecord>{};
    final jobs = planVoice(cfg, entries, const {}, const {});
    await expectLater(
      runVoiceJobs(jobs,
          synth: synth,
          encoder: FakeEncoder(),
          write: (f, b) async => written[f] = b,
          onDone: (f, r) => records[f] = r,
          now: () => '2026-10-23'),
      throwsStateError,
    );
    expect(written.keys, ['bunsik_kw.m4a', 'bunsik_ko.m4a']);
    expect(written['bunsik_kw.m4a'], [1, 2, 3, 9]);
    expect(records['bunsik_ko.m4a']!.reviewed, isFalse);
    expect(records['bunsik_kw.m4a']!.chars, 2);
  });
}
