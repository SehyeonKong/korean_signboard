import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:typecast_dart/typecast_dart.dart';

import 'voice.dart';

/// Typecast로 합성(설계서 15.7). attribution은 source api-page, generatedBy claude-code.
final class TypecastSynth implements SpeechSynth {
  TypecastSynth(this.cfg, {required String apiKey})
      : _client = TypecastClient(apiKey: apiKey, source: 'api-page', generatedBy: 'claude-code');

  final VoiceConfig cfg;
  final TypecastClient _client;

  @override
  Future<Uint8List> synth(VoiceJob job) async {
    final res = await _client.textToSpeech(TtsRequest(
      voiceId: cfg.voiceId,
      text: job.text,
      model: TtsModel.ssfmV30,
      language: LanguageCode.kor,
      prompt: job.kind == VoiceKind.keyword
          ? PresetPrompt(emotionPreset: EmotionPreset.values.byName(cfg.keywordPreset))
          : SmartPrompt(previousText: cfg.sentenceContext),
      output: Output(audioFormat: AudioFormat.wav, audioTempo: cfg.tempo, targetLufs: cfg.targetLufs),
    ));
    return Uint8List.fromList(res.audioData);
  }
}

/// macOS afconvert로 AAC 모노 48kbps m4a.
final class AfconvertEncoder implements AudioEncoder {
  @override
  Future<Uint8List> toM4a(Uint8List wav) async {
    final dir = await Directory.systemTemp.createTemp('ganpan_voice');
    try {
      final inF = File('${dir.path}/in.wav')..writeAsBytesSync(wav);
      final out = '${dir.path}/out.m4a';
      final r = await Process.run('afconvert', ['-f', 'm4af', '-d', 'aac', '-b', '48000', '-c', '1', inF.path, out]);
      if (r.exitCode != 0) throw StateError('afconvert 실패: ${r.stderr}');
      return File(out).readAsBytesSync();
    } finally {
      dir.deleteSync(recursive: true);
    }
  }
}

/// content/audio/index.json 읽기·쓰기(파일 이름 → 기록, 이름순).
Map<String, VoiceRecord> readVoiceIndex(File f) => f.existsSync()
    ? {
        for (final MapEntry(:key, :value) in (jsonDecode(f.readAsStringSync()) as Map<String, Object?>).entries)
          key: VoiceRecord.fromJson(value! as Map<String, Object?>),
      }
    : {};

void writeVoiceIndex(File f, Map<String, VoiceRecord> index) {
  final sorted = {for (final k in index.keys.toList()..sort()) k: index[k]!.toJson()};
  f.writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(sorted)}\n');
}

/// TYPECAST_API_KEY 환경변수, 없으면 저장소 루트 .env.local(gitignore).
String? typecastKey(Directory repoRoot) {
  final env = Platform.environment['TYPECAST_API_KEY'];
  if (env != null && env.isNotEmpty) return env;
  final f = File('${repoRoot.path}/.env.local');
  if (!f.existsSync()) return null;
  for (final line in f.readAsLinesSync()) {
    final m = RegExp(r'^\s*TYPECAST_API_KEY\s*=\s*"?([^"\s]+)"?').firstMatch(line);
    if (m != null) return m[1];
  }
  return null;
}
