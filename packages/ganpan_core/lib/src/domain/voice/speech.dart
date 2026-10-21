import 'dart:typed_data';

enum SpeechKind { keyword, sentence, raw }

/// pack = 팩에 미리 만든 음성, remote = Worker 생성(v1.2), device = 기기 TTS.
enum SpeechStage { pack, remote, device }

final class SpeechRequest {
  const SpeechRequest({required this.text, required this.kind, this.entryId});

  /// 실제로 읽을 문장(speechText가 있으면 그것).
  final String text;
  final SpeechKind kind;

  /// 사전 항목이면 팩 음성 조회에 쓴다.
  final String? entryId;
}

sealed class SpeechClip {
  const SpeechClip();
}

/// asset 키(assets/…) 또는 파일 경로.
final class FileClip extends SpeechClip {
  const FileClip(this.path);

  final String path;

  @override
  bool operator ==(Object other) => other is FileClip && other.path == path;

  @override
  int get hashCode => path.hashCode;
}

final class BytesClip extends SpeechClip {
  const BytesClip(this.bytes, this.mime);

  final Uint8List bytes;
  final String mime;
}

/// 시도할 단계 순서(설계서 15.2). 순수 함수.
abstract final class SpeechPlan {
  static List<SpeechStage> stages({
    required bool hasPackClip,
    required bool remoteEnabled,
    required bool online,
    required bool signedIn,
    required DateTime now,
    required DateTime? remoteCooldownUntil,
  }) {
    if (hasPackClip) return const [SpeechStage.pack, SpeechStage.device]; // 팩 파일 손상 대비 device 유지
    final cooling = remoteCooldownUntil != null && now.isBefore(remoteCooldownUntil);
    if (remoteEnabled && online && signedIn && !cooling) return const [SpeechStage.remote, SpeechStage.device];
    return const [SpeechStage.device];
  }
}

sealed class SpeakResult {
  const SpeakResult();
}

final class Played extends SpeakResult {
  const Played(this.stage, {this.firstDeviceFallback = false});

  final SpeechStage stage;

  /// 기기 음성으로 처음 재생했다("device voice" 1회 표시, FR-VOICE-07).
  final bool firstDeviceFallback;

  @override
  bool operator ==(Object other) =>
      other is Played && other.stage == stage && other.firstDeviceFallback == firstDeviceFallback;

  @override
  int get hashCode => Object.hash(stage, firstDeviceFallback);

  @override
  String toString() => 'Played(${stage.name}, first: $firstDeviceFallback)';
}

/// 재생할 방법이 없다(🔊 비활성화 + 설치 안내, FR-VOICE-08).
final class Unavailable extends SpeakResult {
  const Unavailable();

  @override
  bool operator ==(Object other) => other is Unavailable;

  @override
  int get hashCode => 0;
}

/// 더 새 요청이 들어와 이 요청은 버렸다.
final class Superseded extends SpeakResult {
  const Superseded();

  @override
  bool operator ==(Object other) => other is Superseded;

  @override
  int get hashCode => 1;
}
