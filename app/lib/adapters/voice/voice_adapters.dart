import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:ganpan_core/ganpan_core.dart';
import 'package:just_audio/just_audio.dart' as ja;

/// 1단계: 활성 팩의 entries.json에 있는 audio 경로(설계서 15.5).
final class PackAudioSource implements SpeechSource {
  PackAudioSource(this._dictionary, this._locate);

  final DictionaryRepository _dictionary;
  final String Function(String packPath) _locate;

  @override
  SpeechStage get stage => SpeechStage.pack;

  @override
  Future<SpeechClip?> find(SpeechRequest r, {required Duration timeout}) async {
    final id = r.entryId;
    if (id == null) return null;
    final entry = await _dictionary.byId(id);
    final path = switch (r.kind) {
      SpeechKind.keyword => entry?.audio?.keyword,
      SpeechKind.sentence => entry?.audio?.sentence,
      SpeechKind.raw => null,
    };
    return path == null ? null : FileClip(_locate(path));
  }
}

/// just_audio 재생기. 불러오기에 실패하면(손상 파일) 예외 → SpeakText가 다음 단계로 넘어간다.
final class JustAudioPlayer implements AudioPlayer {
  final ja.AudioPlayer _player = ja.AudioPlayer();

  @override
  Future<void> play(SpeechClip clip) async {
    switch (clip) {
      case FileClip(:final path):
        if (path.startsWith('assets/')) {
          await _player.setAsset(path);
        } else {
          await _player.setFilePath(path);
        }
      case BytesClip():
        throw UnsupportedError('BytesClip은 2단계(v1.2)에서 지원');
    }
    unawaited(_player.play()); // 끝날 때까지 기다리지 않는다
  }

  @override
  Future<void> stop() => _player.stop();

  Future<void> dispose() => _player.dispose();
}

/// 3단계: 기기 TTS(ko-KR).
final class FlutterDeviceTts implements DeviceTts {
  final FlutterTts _tts = FlutterTts();
  bool? _korean;

  @override
  Future<bool> hasKoreanVoice() async {
    if (_korean != null) return _korean!;
    try {
      final ok = await _tts.isLanguageAvailable('ko-KR');
      _korean = ok == true || ok == 1;
      if (_korean!) await _tts.setLanguage('ko-KR');
    } catch (_) {
      _korean = false;
    }
    return _korean!;
  }

  @override
  Future<void> speak(String text, {double rate = 0.9}) async {
    await _tts.setSpeechRate(rate * 0.5); // flutter_tts 0.5 ≈ 보통 속도
    await _tts.speak(text);
  }

  @override
  Future<void> stop() async => _tts.stop();
}
