import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/adapters/content/pack_dictionary_repository.dart';
import 'package:ganpan/adapters/content/pack_reader.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../../../packages/ganpan_core/test/fakes/fakes.dart';
import '../../support/test_app.dart';

Future<void> _settle(WidgetTester t, {int frames = 3}) async {
  await settleApp(t);
  for (var i = 0; i < frames; i++) {
    await t.pump(const Duration(milliseconds: 400));
  }
}

Future<void> _playRound(WidgetTester t) async {
  for (var i = 0; i < 10; i++) {
    await t.tap(find.text('Got it'));
    await _settle(t, frames: 2);
  }
  await _settle(t);
}

void main() {
  testWidgets('10장을 마치면 도착 화면: 정거장·처음 맞힌 수·별 3·다음 정거장', (t) async {
    await t.pumpWidget(testApp());
    await _settle(t);
    await _playRound(t);
    expect(find.text('Incheon Airport'), findsOneWidget);
    expect(find.text('10 / 10'), findsOneWidget);
    expect(find.text('Incheon Chinatown'), findsOneWidget); // 다음 정거장 미리보기
    expect(find.text('Fly again'), findsOneWidget); // 별 3개면 Fly again
  });

  testWidgets('Next flight → 노선도에서 다음 정거장이 현재, Fly to 버튼 (AC-47)', (t) async {
    final study = InMemoryStudyRepository();
    await t.pumpWidget(testApp(overrides: testOverrides(study: study)));
    await _settle(t);
    await _playRound(t);
    await t.tap(find.text('Next flight'));
    await _settle(t, frames: 12); // 비행 1.7초 + 쉬는 시간
    expect((await t.runAsync(() => study.trip()))!.currentStopId, 'chinatown');
    expect(find.text('NEXT FLIGHT'), findsOneWidget);
    expect(find.textContaining('Fly to Incheon Chinatown'), findsOneWidget);

    await t.tap(find.textContaining('Fly to Incheon Chinatown'));
    await _settle(t);
    expect(find.text('Got it'), findsOneWidget);
    expect(find.text('02'), findsOneWidget); // 회차 02
  });

  testWidgets('Retry → 같은 10장, 정거장 그대로, 회차 번호 +1 (AC-47)', (t) async {
    final study = InMemoryStudyRepository();
    await t.pumpWidget(testApp(overrides: testOverrides(study: study)));
    await _settle(t);
    final first = (await t.runAsync(() => study.openRound()))!;
    await _playRound(t);
    await t.tap(find.text('Fly again'));
    await _settle(t);
    final again = (await t.runAsync(() => study.openRound()))!;
    expect(again.entryIds, first.entryIds);
    expect(again.stopId, 'incheon');
    expect(again.no, 2);
  });

  testWidgets('완주 후 노선도: Trip complete 띠, 정거장을 누르면 그곳이 다음 목적지 (AC-48)', (
    t,
  ) async {
    final study = InMemoryStudyRepository();
    final dict = PackDictionaryRepository(BundledPackReader());
    final stops = (await t.runAsync(dict.stops))!;
    final t0 = DateTime.utc(2026, 10, 1);
    await t.runAsync(
      () => study.saveTrip(
        TripProgress(
          currentStopId: stops.ordered.last.id,
          roundNo: 40,
          completedAt: t0,
          records: {
            for (final s in stops.ordered)
              s.id: StopRecord(
                bestStars: 1 + s.order % 3,
                clearedAt: t0,
                firstSeenAt: t0,
                visitedAt: t0,
              ),
          },
        ),
      ),
    );
    await t.pumpWidget(testApp(overrides: testOverrides(study: study)));
    await _settle(t);
    await t.tap(find.bySemanticsLabel(RegExp('^Route map')));
    await _settle(t);
    expect(find.textContaining('Trip complete', findRichText: true), findsOneWidget);

    // 회차가 열려 있지만 채점 전이므로 고를 수 있다
    await t.scrollUntilVisible(
      find.text('Myeong-dong'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await t.tap(find.text('Myeong-dong'));
    await _settle(t, frames: 12);
    expect((await t.runAsync(study.trip))!.currentStopId, 'myeongdong');
    expect(
      (await t.runAsync(study.trip))!.records['myeongdong']!.bestStars,
      isPositive,
    ); // 별은 그대로
    await t.tap(find.textContaining('Fly to Myeong-dong'));
    await _settle(t);
    expect((await t.runAsync(study.openRound))!.stopId, 'myeongdong');
  });

  testWidgets('완주 전에도 회차 도중 노선도에서 별 받은 정거장을 다시 고른다', (t) async {
    final study = InMemoryStudyRepository();
    final dict = PackDictionaryRepository(BundledPackReader());
    final stops = (await t.runAsync(dict.stops))!.ordered;
    final t0 = DateTime.utc(2026, 10, 1);
    await t.runAsync(
      () => study.saveTrip(
        TripProgress(
          currentStopId: stops[3].id,
          roundNo: 3,
          records: {
            for (final (i, s) in stops.indexed)
              s.id: StopRecord(
                bestStars: i < 3 ? 2 : 0,
                clearedAt: i < 3 ? t0 : null,
                firstSeenAt: t0,
                visitedAt: i < 3 ? t0 : null,
              ),
          },
        ),
      ),
    );
    await t.pumpWidget(testApp(overrides: testOverrides(study: study)));
    await _settle(t);
    await t.tap(find.text('Got it')); // 회차 시작(채점 1장)
    await _settle(t);
    await t.tap(find.bySemanticsLabel(RegExp('^Route map')));
    await _settle(t);

    await t.scrollUntilVisible(find.text('Incheon Airport'), -300, scrollable: find.byType(Scrollable).first);
    await t.tap(find.text('Incheon Airport'));
    await _settle(t, frames: 12);
    expect((await t.runAsync(study.trip))!.currentStopId, stops.first.id);
    expect((await t.runAsync(study.openRound)), isNull, reason: '하던 회차는 닫힘');
  });
}
