import '../../domain/voice/speech.dart';

/// 1·2단계 음성 공급원(설계서 15.3).
abstract interface class SpeechSource {
  SpeechStage get stage;
  Future<SpeechClip?> find(SpeechRequest r, {required Duration timeout});
}

abstract interface class AudioPlayer {
  Future<void> play(SpeechClip clip);
  Future<void> stop();
}

abstract interface class DeviceTts {
  Future<bool> hasKoreanVoice();
  Future<void> speak(String text, {double rate});
  Future<void> stop();
}
