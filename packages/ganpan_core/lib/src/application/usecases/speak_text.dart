import '../../domain/voice/speech.dart';
import '../ports/settings_repository.dart';
import '../ports/voice_ports.dart';

/// 🔊와 자동 재생의 단일 경로(설계서 15.4). MVP는 1단계(팩) → 3단계(기기).
/// 2단계(Worker, v1.2)는 같은 순서 규칙(SpeechPlan)에 [SpeechSource]를 더하면 된다.
final class SpeakText {
  SpeakText({required this.pack, required this.player, required this.tts, required this.settings});

  final SpeechSource pack;
  final AudioPlayer player;
  final DeviceTts tts;
  final SettingsRepository settings;

  int _token = 0;

  Future<SpeakResult> call(SpeechRequest request) async {
    final token = ++_token;
    await stop();
    final stages = SpeechPlan.stages(
      hasPackClip: request.entryId != null,
      // 2단계(v1.2)를 켤 때 Connectivity·SessionInfo·Clock·쉬기 저장소를 주입한다
      remoteEnabled: false,
      online: false,
      signedIn: false,
      now: DateTime.utc(1970),
      remoteCooldownUntil: null,
    );
    for (final stage in stages) {
      switch (stage) {
        case SpeechStage.pack:
          final clip = await pack.find(request, timeout: const Duration(milliseconds: 300));
          if (token != _token) return const Superseded();
          if (clip == null) continue;
          try {
            await player.play(clip);
            return const Played(SpeechStage.pack);
          } catch (_) {
            continue; // 손상된 파일 등 → 다음 단계
          }
        case SpeechStage.remote:
          continue;
        case SpeechStage.device:
          if (!await tts.hasKoreanVoice()) continue;
          if (token != _token) return const Superseded();
          await tts.speak(request.text, rate: 0.9);
          final s = await settings.load();
          if (s.deviceVoiceNoticeShown) return const Played(SpeechStage.device);
          await settings.save(s.copyWith(deviceVoiceNoticeShown: true));
          return const Played(SpeechStage.device, firstDeviceFallback: true);
      }
    }
    return const Unavailable();
  }

  /// 화면을 떠날 때(FR-VOICE-09).
  Future<void> stop() async {
    await player.stop();
    await tts.stop();
  }
}
