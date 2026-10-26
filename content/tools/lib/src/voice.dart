import 'dart:typed_data';

import 'package:ganpan_core/ganpan_core.dart';

/// 팩 음성 설정(content/voice.json, 설계서 15.2·15.7). 빌드 도구·Worker·앱이 같은 값을 읽는다.
final class VoiceConfig {
  const VoiceConfig({
    required this.provider,
    required this.voiceId,
    required this.model,
    required this.tempo,
    required this.targetLufs,
    required this.keywordPreset,
    required this.sentenceContext,
  });

  factory VoiceConfig.fromJson(Map<String, Object?> j) => VoiceConfig(
        provider: j['provider']! as String,
        voiceId: j['voiceId']! as String,
        model: j['model']! as String,
        tempo: (j['tempo']! as num).toDouble(),
        targetLufs: (j['targetLufs']! as num).toDouble(),
        keywordPreset: j['keywordPreset']! as String,
        sentenceContext: j['sentenceContext']! as String,
      );

  final String provider;
  final String voiceId;
  final String model;
  final double tempo;
  final double targetLufs;
  final String keywordPreset;
  final String sentenceContext;

  /// 이 값이 바뀌면 다시 생성한다(목소리·모델·속도·음량·종류·글자). 해시 대신 구성 문자열 그대로 둔다.
  String key(VoiceKind kind, String text) =>
      [provider, voiceId, model, tempo, targetLufs, kind.name, normalizeSpeech(text)].join('|');
}

enum VoiceKind {
  /// 키워드(파일 접미 kw).
  keyword('kw'),

  /// 한 문장(파일 접미 ko).
  sentence('ko');

  const VoiceKind(this.suffix);
  final String suffix;
}

/// 앞뒤 공백 제거, 연속 공백 하나로(같은 문장이 다른 키가 되지 않게, 설계서 15.2).
String normalizeSpeech(String s) => s.trim().replaceAll(RegExp(r'\s+'), ' ');

/// content/audio/index.json의 한 클립 기록.
final class VoiceRecord {
  const VoiceRecord({required this.key, required this.chars, required this.generatedAt, required this.reviewed});

  factory VoiceRecord.fromJson(Map<String, Object?> j) => VoiceRecord(
        key: j['key']! as String,
        chars: j['chars']! as int,
        generatedAt: j['generatedAt']! as String,
        reviewed: j['reviewed']! as bool,
      );

  final String key;
  final int chars;
  final String generatedAt;

  /// 운영자가 들어보고 확인했는지(설계서 15.7, D42 청취 검수).
  final bool reviewed;

  Map<String, Object?> toJson() => {'key': key, 'chars': chars, 'generatedAt': generatedAt, 'reviewed': reviewed};
}

/// 생성할 클립 하나.
final class VoiceJob {
  const VoiceJob(this.entryId, this.kind, this.text, this.key);

  final String entryId;
  final VoiceKind kind;
  final String text;
  final String key;

  String get file => '${entryId}_${kind.suffix}.m4a';

  @override
  String toString() => '$file "$text"';
}

/// 바뀌었거나 파일이 없는 클립만 고른다(설계서 15.7). [index]는 '{id}_{kw|ko}.m4a' → 기록.
List<VoiceJob> planVoice(VoiceConfig cfg, List<SignEntry> entries, Map<String, VoiceRecord> index, Set<String> files) {
  final jobs = <VoiceJob>[];
  for (final e in entries) {
    for (final (kind, text) in [(VoiceKind.keyword, e.speechText ?? e.keyword), (VoiceKind.sentence, e.sentenceKo)]) {
      final job = VoiceJob(e.id, kind, normalizeSpeech(text), cfg.key(kind, text));
      if (index[job.file]?.key != job.key || !files.contains(job.file)) jobs.add(job);
    }
  }
  return jobs;
}

/// 음성 합성(Typecast). 테스트는 가짜.
abstract interface class SpeechSynth {
  /// WAV 바이트.
  Future<Uint8List> synth(VoiceJob job);
}

/// WAV → AAC 모노 48kbps m4a(macOS afconvert). 테스트는 가짜.
abstract interface class AudioEncoder {
  Future<Uint8List> toM4a(Uint8List wav);
}

/// [jobs]를 순서대로 만들고 기록을 돌려준다. 하나가 실패하면 거기서 멈추고 그때까지의 기록을 [onDone]으로 이미 넘긴 상태.
/// [write]는 파일 쓰기, [now]는 생성 시각.
Future<int> runVoiceJobs(
  List<VoiceJob> jobs, {
  required SpeechSynth synth,
  required AudioEncoder encoder,
  required Future<void> Function(String file, Uint8List bytes) write,
  required void Function(String file, VoiceRecord record) onDone,
  required String Function() now,
}) async {
  var n = 0;
  for (final j in jobs) {
    final m4a = await encoder.toM4a(await synth.synth(j));
    await write(j.file, m4a);
    onDone(j.file, VoiceRecord(key: j.key, chars: j.text.runes.length, generatedAt: now(), reviewed: false));
    n++;
  }
  return n;
}

/// 출시 빌드에 넣을 음성: index.json에서 reviewed인 .m4a만(PRD 9.3 검수 후 팩에 넣는다).
Set<String> reviewedClips(Set<String> files, Map<String, VoiceRecord> index) =>
    {for (final f in files) if (f.endsWith('.m4a') && (index[f]?.reviewed ?? false)) f};
