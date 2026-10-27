import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../../../packages/ganpan_core/test/fakes/fakes.dart';
import '../../support/test_app.dart';

Future<void> _settle(WidgetTester t) async {
  await settleApp(t);
  await t.pump(const Duration(milliseconds: 400));
}

/// 팩 음성이 하나도 없는 경우(D42부터 내장 팩은 모든 항목에 음성이 있다).
final class _NoPackAudio implements SpeechSource {
  @override
  SpeechStage get stage => SpeechStage.pack;

  @override
  Future<SpeechClip?> find(SpeechRequest r, {required Duration timeout}) async => null;
}

/// 한솥 → 파리바게뜨 → 호떡 → 분식 순서로 나오는 작은 사전.
const _ids = ['hansot', 'parisbaguette', 'hotteok', 'bunsik'];

void main() {
  testWidgets('뒤집어도 소리 없음(기본), 🔊는 팩 음성, 문장 버튼은 문장 음성 (AC-31, FR-SWIPE-15)', (t) async {
    final player = RecordingPlayer();
    await t.pumpWidget(testApp(overrides: testOverrides(player: player, only: _ids)));
    await _settle(t);
    expect(find.text('What kind of place is this?'), findsWidgets);

    await t.tap(find.byKey(const ValueKey('swipe-card')));
    await _settle(t);
    expect(find.text('Lunch box shop'), findsOneWidget);
    expect(player.played, isEmpty);

    await t.tap(find.bySemanticsLabel('Play pronunciation'));
    await _settle(t);
    expect(player.played, [const FileClip('assets/pack/audio/hansot_kw.m4a')]);

    await t.tap(find.bySemanticsLabel('Play sentence'));
    await _settle(t);
    expect(player.played.last, const FileClip('assets/pack/audio/hansot_ko.m4a'));
  });

  testWidgets('Got it → 기록 1건, 다음 카드. Again → 뒤집히고 넘어가지 않음', (t) async {
    final study = InMemoryStudyRepository();
    await t.pumpWidget(testApp(overrides: testOverrides(study: study, only: _ids)));
    await _settle(t);

    await t.tap(find.text('Got it'));
    await _settle(t);
    expect((await t.runAsync(() => study.logs('hansot')))!.single.rating, Rating.good);

    await t.tap(find.text('Again'));
    await _settle(t);
    expect(find.text('Bakery chain'), findsOneWidget); // 파리바게뜨 뒷면
    expect((await t.runAsync(() => study.logs('parisbaguette')))!.single.rating, Rating.again);
  });

  testWidgets('팩 음성이 없고 기기 한국어 음성도 없으면 설치 안내 (AC-33)', (t) async {
    final tts = RecordingTts()..korean = false;
    final player = RecordingPlayer();
    await t.pumpWidget(testApp(overrides: testOverrides(player: player, tts: tts, only: _ids, packAudio: _NoPackAudio())));
    await _settle(t);
    await t.tap(find.byKey(const ValueKey('swipe-card')));
    await _settle(t);
    expect(find.text('Lunch box shop'), findsOneWidget); // 한솥 뒷면
    expect(player.played, isEmpty);
    await t.tap(find.bySemanticsLabel('Play pronunciation'));
    await _settle(t);
    expect(find.textContaining('No Korean voice'), findsOneWidget);
  });

  testWidgets('설정에서 자동 재생을 켜면 뒷면이 보일 때 키워드를 읽는다 (FR-SWIPE-15)', (t) async {
    final player = RecordingPlayer();
    final settings = InMemorySettingsRepository();
    await t.runAsync(() => settings.save(const Settings(autoPlay: true)));
    await t.pumpWidget(testApp(overrides: testOverrides(player: player, settings: settings, only: _ids)));
    await _settle(t);
    await t.tap(find.byKey(const ValueKey('swipe-card')));
    await _settle(t);
    expect(player.played, [const FileClip('assets/pack/audio/hansot_kw.m4a')]);
  });
}
