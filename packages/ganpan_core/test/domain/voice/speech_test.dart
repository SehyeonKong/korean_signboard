import 'dart:async';

import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

import '../../fakes/fakes.dart';

final _t0 = DateTime.utc(2026, 10, 21, 9);

List<SpeechStage> _plan({
  bool pack = false,
  bool remote = true,
  bool online = true,
  bool signedIn = true,
  DateTime? cooldown,
}) =>
    SpeechPlan.stages(
      hasPackClip: pack,
      remoteEnabled: remote,
      online: online,
      signedIn: signedIn,
      now: _t0,
      remoteCooldownUntil: cooldown,
    );

/// 정해 둔 클립을 돌려주는 1단계 가짜.
final class _Source implements SpeechSource {
  _Source([this.clip]);

  SpeechClip? clip;
  Completer<void>? gate;

  @override
  SpeechStage get stage => SpeechStage.pack;

  @override
  Future<SpeechClip?> find(SpeechRequest r, {required Duration timeout}) async {
    await gate?.future;
    return clip;
  }
}

final class _Player implements AudioPlayer {
  final played = <SpeechClip>[];
  int stops = 0;
  bool broken = false;

  @override
  Future<void> play(SpeechClip clip) async {
    if (broken) throw StateError('손상된 파일');
    played.add(clip);
  }

  @override
  Future<void> stop() async => stops++;
}

final class _Tts implements DeviceTts {
  _Tts({this.korean = true});

  bool korean;
  final spoken = <String>[];
  int stops = 0;

  @override
  Future<bool> hasKoreanVoice() async => korean;

  @override
  Future<void> speak(String text, {double rate = 1}) async => spoken.add(text);

  @override
  Future<void> stop() async => stops++;
}

void main() {
  group('SpeechPlan (설계서 15.2)', () {
    test('팩 클립 있음 → [pack, device]', () => expect(_plan(pack: true), [SpeechStage.pack, SpeechStage.device]));

    test('팩 없음 + 조건 모두 충족 → [remote, device]', () {
      expect(_plan(), [SpeechStage.remote, SpeechStage.device]);
    });

    test('오프라인·로그아웃·플래그 꺼짐 → [device]', () {
      expect(_plan(online: false), [SpeechStage.device]);
      expect(_plan(signedIn: false), [SpeechStage.device]);
      expect(_plan(remote: false), [SpeechStage.device]);
    });

    test('쉬는 중이면 [device], 쉬기가 끝나면 remote 복귀', () {
      expect(_plan(cooldown: _t0.add(const Duration(minutes: 1))), [SpeechStage.device]);
      expect(_plan(cooldown: _t0), [SpeechStage.remote, SpeechStage.device]);
    });
  });

  group('SpeakText (1·3단계, MVP)', () {
    const req = SpeechRequest(text: '약국', kind: SpeechKind.keyword, entryId: 'yakguk');
    late _Source source;
    late _Player player;
    late _Tts tts;
    late InMemorySettingsRepository settings;
    SpeakText make() => SpeakText(pack: source, player: player, tts: tts, settings: settings);

    setUp(() {
      source = _Source(const FileClip('assets/pack/audio/yakguk_kw.m4a'));
      player = _Player();
      tts = _Tts();
      settings = InMemorySettingsRepository();
    });

    test('팩 클립이 있으면 그것을 재생(AC-31)', () async {
      final r = await make()(req);
      expect(r, const Played(SpeechStage.pack));
      expect(player.played, hasLength(1));
      expect(tts.spoken, isEmpty);
    });

    test('재생 전에 이전 소리를 멈춘다(FR-VOICE-09)', () async {
      await make()(req);
      expect(player.stops, 1);
      expect(tts.stops, 1);
    });

    test('팩 파일이 손상되면 기기 음성, 첫 번째만 알림(AC-32)', () async {
      player.broken = true;
      final s = make();
      expect(await s(req), const Played(SpeechStage.device, firstDeviceFallback: true));
      expect(tts.spoken, ['약국']);
      expect(await s(req), const Played(SpeechStage.device));
      expect((await settings.load()).deviceVoiceNoticeShown, isTrue);
    });

    test('팩 클립이 없으면 기기 음성', () async {
      source.clip = null;
      expect((await make()(req)), isA<Played>().having((p) => p.stage, 'stage', SpeechStage.device));
    });

    test('기기에 한국어 음성도 없으면 Unavailable(AC-33)', () async {
      source.clip = null;
      tts.korean = false;
      expect(await make()(req), const Unavailable());
    });

    test('요청 없는 항목(entryId 없음)은 바로 기기 음성', () async {
      final r = await make()(const SpeechRequest(text: '안녕', kind: SpeechKind.raw));
      expect((r as Played).stage, SpeechStage.device);
      expect(player.played, isEmpty);
    });

    test('늦게 끝난 이전 요청은 재생하지 않는다(새 요청이 이김)', () async {
      final s = make();
      source.gate = Completer<void>();
      final first = s(req);
      source.gate = null;
      final second = await s(const SpeechRequest(text: '두통약 있어요?', kind: SpeechKind.sentence, entryId: 'yakguk'));
      expect(second, const Played(SpeechStage.pack));
      // 첫 요청의 gate를 연다
      expect(await first.timeout(const Duration(milliseconds: 50), onTimeout: () => const Superseded()),
          const Superseded());
      expect(player.played, hasLength(1));
    });

    test('stop은 둘 다 멈춘다', () async {
      await make().stop();
      expect((player.stops, tts.stops), (1, 1));
    });
  });
}
