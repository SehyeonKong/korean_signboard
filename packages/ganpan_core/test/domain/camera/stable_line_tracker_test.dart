import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

/// 0~1 상자 (x, y, w, h)인 줄.
RecognizedLine line(String text, double x, double y, double w, double h) =>
    RecognizedLine(text, Quad(NormPoint(x, y), NormPoint(x + w, y), NormPoint(x + w, y + h), NormPoint(x, y + h)));

FrameResult frame(int ms, List<RecognizedLine> lines) =>
    FrameResult(Duration(milliseconds: ms), lines, const ImageSize(720, 1280));

List<T> only<T>(List<TrackEvent> events) => events.whereType<T>().toList();

void main() {
  late StableLineTracker tracker;
  setUp(() => tracker = StableLineTracker());

  final yak = line('약국', 0.2, 0.2, 0.4, 0.1);

  test('처음 보는 줄은 TrackStarted', () {
    final e = tracker.update(frame(0, [yak]));
    final s = only<TrackStarted>(e).single;
    expect(s.text, '약국');
    expect(tracker.tracks.single.id, s.trackId);
  });

  group('안정 판정(AC-14)', () {
    test('0.39초까지는 StableReached 없음, 0.4초에 한 번', () {
      tracker.update(frame(0, [yak]));
      expect(only<StableReached>(tracker.update(frame(200, [yak]))), isEmpty);
      expect(only<StableReached>(tracker.update(frame(390, [yak]))), isEmpty);
      final st = only<StableReached>(tracker.update(frame(400, [yak]))).single;
      expect(st.text, '약국');
      expect(tracker.tracks.single.stable, isTrue);
    });

    test('StableReached는 트랙마다 한 번만', () {
      for (final t in [0, 400, 600, 800, 1500]) {
        final n = only<StableReached>(tracker.update(frame(t, [yak]))).length;
        expect(n, t == 400 ? 1 : 0, reason: '$t ms');
      }
    });

    test('안정 시간은 설정으로 바꾼다(0.2초)', () {
      tracker = StableLineTracker(stableFor: const Duration(milliseconds: 200));
      tracker.update(frame(0, [yak]));
      expect(only<StableReached>(tracker.update(frame(200, [yak]))), hasLength(1));
    });

    test('0.39초에서 끊기면(1초 뒤 lost) 안정 없이 끝난다', () {
      tracker.update(frame(0, [yak]));
      tracker.update(frame(390, [yak]));
      final e = tracker.update(frame(1390, []));
      expect(only<TrackLost>(e), hasLength(1));
      expect(only<StableReached>(e), isEmpty);
    });
  });

  group('같은 줄 판정(FR-CAM-03)', () {
    test('IoU 0.5 이상이면 같은 트랙(TrackMoved), 미만이면 새 트랙(거리 규칙 끔)', () {
      // 0.4×0.1 상자를 오른쪽으로 d만큼 옮기면 IoU = (0.4−d)/(0.4+d)
      tracker = StableLineTracker(maxShift: 0);
      final first = only<TrackStarted>(tracker.update(frame(0, [yak]))).single.trackId;
      final same = tracker.update(frame(100, [line('약국', 0.33, 0.2, 0.4, 0.1)])); // IoU ≈ 0.509
      expect(only<TrackMoved>(same).single.trackId, first);

      tracker = StableLineTracker(maxShift: 0);
      tracker.update(frame(0, [yak]));
      final other = tracker.update(frame(100, [line('약국', 0.2 + 0.1355, 0.2, 0.4, 0.1)])); // IoU ≈ 0.494
      expect(only<TrackStarted>(other), hasLength(1));
      expect(only<TrackMoved>(other), isEmpty);
    });

    test('공백·기호·대소문자만 다르면 같은 글자', () {
      tracker.update(frame(0, [line('GS25 편의점', 0.2, 0.2, 0.4, 0.1)]));
      final e = tracker.update(frame(100, [line('gs25편의점.', 0.2, 0.2, 0.4, 0.1)]));
      expect(only<TrackMoved>(e), hasLength(1));
    });

    test('자모 편집거리 1이면 같은 트랙, 2 이상이면 거의 같은 자리(IoU 0.7 이상)일 때만 같은 트랙', () {
      tracker.update(frame(0, [line('한국은행 총재', 0.2, 0.2, 0.4, 0.1)]));
      expect(only<TrackMoved>(tracker.update(frame(100, [line('한국은행 종재', 0.2, 0.2, 0.4, 0.1)]))), hasLength(1));

      tracker = StableLineTracker();
      tracker.update(frame(0, [yak]));
      // ㄱ+ㅜ+ㄱ → ㅅ+ㅏ: 같은 자리면 같은 줄의 잘못 읽기로 본다
      expect(only<TrackMoved>(tracker.update(frame(100, [line('약사', 0.2, 0.2, 0.4, 0.1)]))), hasLength(1));
      // 조금 옆(IoU 약 0.67)이면 다른 줄
      tracker = StableLineTracker();
      tracker.update(frame(0, [yak]));
      final e = tracker.update(frame(100, [line('약사', 0.28, 0.2, 0.4, 0.1)]));
      expect(only<TrackStarted>(e), hasLength(1));
    });

    test('TrackMoved는 새 꼭짓점을 싣는다', () {
      tracker.update(frame(0, [yak]));
      final moved = line('약국', 0.22, 0.21, 0.4, 0.1);
      expect(only<TrackMoved>(tracker.update(frame(100, [moved]))).single.quad, moved.quad);
      expect(tracker.tracks.single.quad, moved.quad);
    });
  });

  group('움직임 허용(겹침이 모자랄 때, 사용자 결정 2026-10-22)', () {
    // 세운 이미지 720×1280. 약국 상자 0.4×0.1 → 288×128px, 긴 변 288px.
    test('글자가 같고 중심이 긴 변 1배 안으로 움직였으면 같은 트랙', () {
      final id = only<TrackStarted>(tracker.update(frame(0, [yak]))).single.trackId;
      // 오른쪽으로 0.35(252px): IoU ≈ 0.07, 이동 252px ≤ 288px
      final e = tracker.update(frame(400, [line('약국', 0.55, 0.2, 0.4, 0.1)]));
      expect(only<TrackMoved>(e).single.trackId, id);
      expect(only<StableReached>(e), hasLength(1), reason: '같은 트랙이라 0.4초 안정이 이어진다');
    });

    test('긴 변 1배보다 멀리 움직이면 새 트랙', () {
      tracker.update(frame(0, [yak]));
      // 아래로 0.25(320px) > 288px
      expect(only<TrackStarted>(tracker.update(frame(100, [line('약국', 0.2, 0.45, 0.4, 0.1)]))), hasLength(1));
    });

    test('자모 1 차이까지는 움직여도 이어진다', () {
      final id = only<TrackStarted>(tracker.update(frame(0, [yak]))).single.trackId;
      expect(only<TrackMoved>(tracker.update(frame(100, [line('약극', 0.5, 0.2, 0.4, 0.1)]))).single.trackId, id);
    });

    test('글자가 다르면 가까워도 새 트랙', () {
      tracker.update(frame(0, [yak]));
      expect(only<TrackStarted>(tracker.update(frame(100, [line('카페', 0.5, 0.2, 0.4, 0.1)]))), hasLength(1));
    });

    test('크기가 1.5배를 넘게 바뀌면 새 트랙', () {
      tracker.update(frame(0, [yak]));
      expect(only<TrackStarted>(tracker.update(frame(100, [line('약국', 0.3, 0.25, 0.65, 0.16)]))), hasLength(1));
    });

    test('겹침으로 맞는 줄이 거리로 맞는 줄보다 먼저 트랙을 가진다', () {
      final id = only<TrackStarted>(tracker.update(frame(0, [yak]))).single.trackId;
      final near = line('약국', 0.5, 0.2, 0.4, 0.1); // IoU 낮음, 거리로만 맞음
      final overlap = line('약국', 0.25, 0.2, 0.4, 0.1); // IoU 높음
      final e = tracker.update(frame(100, [near, overlap]));
      expect(only<TrackMoved>(e).single, isA<TrackMoved>().having((m) => m.trackId, 'id', id).having((m) => m.quad, 'quad', overlap.quad));
    });
  });

  group('다수결(FR-OVERLAY-07)', () {
    test('동률이면 가장 최근에 읽은 글자', () {
      for (final (t, s) in [(0, '약국'), (100, '약극')]) {
        tracker.update(frame(t, [line(s, 0.2, 0.2, 0.4, 0.1)]));
      }
      expect(tracker.tracks.single.text, '약극');
    });

    test('트랙 글자는 최근 5프레임 다수결', () {
      for (final (t, s) in [(0, '약국'), (100, '약국'), (200, '약극'), (300, '약국')]) {
        tracker.update(frame(t, [line(s, 0.2, 0.2, 0.4, 0.1)]));
      }
      expect(tracker.tracks.single.text, '약국');
    });

    test('안정 뒤 다수결이 바뀌어 0.8초 이어질 때만 TextChanged(한 번)', () {
      final seq = [
        (0, '약국'), (100, '약국'), (400, '약국'), (500, '약극'), (600, '약극'), (700, '약극'), (800, '약극'), //
        for (var t = 900; t <= 1600; t += 100) (t, '약극'),
      ];
      final changed = <String>[];
      for (final (t, s) in seq) {
        changed.addAll(only<TextChanged>(tracker.update(frame(t, [line(s, 0.2, 0.2, 0.4, 0.1)]))).map((e) => e.text));
      }
      // 5프레임 창: 600ms 약국3·약극2 → 그대로, 700ms 약국2·약극3 → 약극이 다수결, 1500ms에 바꿈
      expect(changed, ['약극']);
    });

    test('안정 전에 바뀐 글자는 TextChanged 없이 StableReached에 실린다', () {
      final events = <TrackEvent>[];
      for (final (t, s) in [(0, '약극'), (100, '약국'), (200, '약국'), (400, '약국')]) {
        events.addAll(tracker.update(frame(t, [line(s, 0.2, 0.2, 0.4, 0.1)])));
      }
      expect(only<TextChanged>(events), isEmpty);
      expect(only<StableReached>(events).single.text, '약국');
    });
  });

  group('추적 잃음', () {
    test('마지막으로 본 뒤 1초가 지나면 TrackLost, 그 전에는 유지', () {
      tracker.update(frame(0, [yak]));
      expect(only<TrackLost>(tracker.update(frame(999, []))), isEmpty);
      expect(only<TrackLost>(tracker.update(frame(1000, []))), hasLength(1));
      expect(tracker.tracks, isEmpty);
    });

    test('잠깐 놓쳤다가(1초 안) 다시 보이면 같은 트랙', () {
      final id = only<TrackStarted>(tracker.update(frame(0, [yak]))).single.trackId;
      tracker.update(frame(300, []));
      expect(only<TrackMoved>(tracker.update(frame(600, [yak]))).single.trackId, id);
    });

    test('잃은 뒤 다시 보이면 새 트랙이고, 다시 0.4초 뒤 안정', () {
      final first = only<TrackStarted>(tracker.update(frame(0, [yak]))).single.trackId;
      tracker.update(frame(400, [yak]));
      tracker.update(frame(1400, []));
      final again = only<TrackStarted>(tracker.update(frame(1500, [yak]))).single.trackId;
      expect(again, isNot(first));
      expect(only<StableReached>(tracker.update(frame(1900, [yak]))), hasLength(1));
    });
  });

  test('여러 줄을 따로 추적한다', () {
    final cafe = line('카페', 0.2, 0.6, 0.3, 0.1);
    tracker.update(frame(0, [yak, cafe]));
    tracker.update(frame(200, [yak]));
    final e = tracker.update(frame(400, [yak, cafe]));
    expect(only<StableReached>(e).map((s) => s.text), unorderedEquals(['약국', '카페']));
    expect(tracker.tracks, hasLength(2));
    expect(only<TrackLost>(tracker.update(frame(1400, [cafe]))).length, 1);
    expect(tracker.tracks.single.text, '카페');
  });

  test('한 프레임의 두 줄이 같은 트랙을 놓고 겨루면 IoU가 큰 쪽이 가진다', () {
    final id = only<TrackStarted>(tracker.update(frame(0, [yak]))).single.trackId;
    final close = line('약국', 0.21, 0.2, 0.4, 0.1);
    final far = line('약국', 0.3, 0.2, 0.4, 0.1);
    final e = tracker.update(frame(100, [far, close]));
    expect(only<TrackMoved>(e).single, isA<TrackMoved>().having((m) => m.trackId, 'id', id).having((m) => m.quad, 'quad', close.quad));
    expect(only<TrackStarted>(e), hasLength(1));
  });

  test('stabilizeAll: 안정 전 트랙을 바로 안정으로(일시정지 프레임, FR-CAM-07), 이미 안정이면 이벤트 없음', () {
    final cafe = line('카페', 0.2, 0.6, 0.3, 0.1);
    tracker.update(frame(0, [yak]));
    tracker.update(frame(400, [yak, cafe]));
    final e = tracker.stabilizeAll();
    expect(e.map((x) => x.text), ['카페']);
    expect(tracker.tracks.every((t) => t.stable), isTrue);
    expect(tracker.stabilizeAll(), isEmpty);
    expect(only<StableReached>(tracker.update(frame(600, [yak, cafe]))), isEmpty, reason: '한 번만');
  });

  test('reset하면 트랙을 모두 지운다(이벤트 없음)', () {
    tracker.update(frame(0, [yak]));
    tracker.reset();
    expect(tracker.tracks, isEmpty);
    expect(only<TrackStarted>(tracker.update(frame(100, [yak]))), hasLength(1));
  });

  test('iou: 겹침/합집합', () {
    expect(iou(const NormRect(x: 0, y: 0, w: 0.2, h: 0.2), const NormRect(x: 0.1, y: 0, w: 0.2, h: 0.2)), closeTo(1 / 3, 1e-9));
    expect(iou(const NormRect(x: 0, y: 0, w: 0.1, h: 0.1), const NormRect(x: 0.5, y: 0.5, w: 0.1, h: 0.1)), 0);
  });

  group('가만히 들고 있으면 글자가 계속 바뀌지 않는다(사용자 보고 10/27)', () {
    final box = (0.2, 0.4, 0.5, 0.06);
    RecognizedLine at(String s) => line(s, box.$1, box.$2, box.$3, box.$4);

    test('OCR이 두 글자를 번갈아 읽어도(한 자모 차이) 안정 뒤 TextChanged가 나지 않는다', () {
      final changed = <String>[];
      for (var i = 0; i < 30; i++) {
        final e = tracker.update(frame(i * 100, [at(i.isEven ? '행복한 고양이' : '행복한 고앙이')]));
        changed.addAll(only<TextChanged>(e).map((c) => c.text));
      }
      expect(changed, isEmpty);
    });

    test('같은 자리에서 두 자모 넘게 다르게 읽혀도 새 트랙(겹친 판)을 만들지 않는다', () {
      for (var i = 0; i < 20; i++) {
        tracker.update(frame(i * 100, [at(i % 3 == 2 ? '행복한 고얌미' : '행복한 고양이')]));
      }
      expect(tracker.tracks, hasLength(1));
      expect(tracker.tracks.single.text, '행복한 고양이');
    });

    test('다른 글자가 계속(1초 넘게) 읽히면 그때 바꾼다', () {
      for (var i = 0; i < 6; i++) {
        tracker.update(frame(i * 100, [at('약국')]));
      }
      final changed = <(int, String)>[];
      for (var i = 6; i < 30; i++) {
        changed.addAll(only<TextChanged>(tracker.update(frame(i * 100, [at('약굴')]))).map((c) => (i * 100, c.text)));
      }
      expect(changed.map((c) => c.$2), ['약굴']);
      expect(changed.single.$1, greaterThanOrEqualTo(1000));
    });
  });

  test('support = 최근 창에서 지금 글자를 읽은 횟수(잘못 읽은 줄은 낮다)', () {
    for (final (t, s) in [(0, '약국'), (100, '약굴'), (200, '약국')]) {
      tracker.update(frame(t, [line(s, 0.2, 0.2, 0.4, 0.1)]));
    }
    expect((tracker.tracks.single.text, tracker.tracks.single.support), ('약국', 2));
  });

  test('띄어쓰기만 다른 읽기는 같은 글자로 센다: 글자 바꾸기 없음, support에 들어감(노트8 10/28 지점·전화 줄)', () {
    final reads = ['대전대청동 일점 042.933. 9995', '대전대청동일점 042.933.9995', '대전대청동 일점 042.933.9995'];
    final changed = <TextChanged>[];
    for (var i = 0; i < 30; i++) {
      changed.addAll(only<TextChanged>(tracker.update(frame(i * 420, [line(reads[i % 3], 0.2, 0.66, 0.56, 0.06)]))));
    }
    expect(changed, isEmpty);
    expect(tracker.tracks.single.support, 5);
  });
}

