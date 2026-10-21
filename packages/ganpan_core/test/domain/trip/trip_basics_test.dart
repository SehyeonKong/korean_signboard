import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

Stop _stop(String id, int order, {String region = 'seoul'}) =>
    Stop(id: id, order: order, regionId: region, name: {'en': id, 'ko': id});

void main() {
  group('StopCatalog', () {
    final catalog = StopCatalog(
      regions: const [Region(id: 'seoul', order: 200, name: {'en': 'Seoul'})],
      stops: [_stop('b', 600), _stop('a', 500), _stop('c', 550)],
    );

    test('ordered = order 오름차순, 표시 번호는 위치 + 1', () {
      expect(catalog.ordered.map((s) => s.id), ['a', 'c', 'b']);
      expect(catalog.displayNo('c'), 2);
      expect(catalog.displayNo('nope'), isNull);
    });

    test('byId, after(order)', () {
      expect(catalog.byId('b')!.order, 600);
      expect(catalog.after(500)!.id, 'c');
      expect(catalog.after(600), isNull);
    });

    test('stops.json을 읽는다(PRD 7.1a)', () {
      final c = StopCatalog.fromJson({
        'regions': [
          {'id': 'seoul', 'order': 200, 'name': {'en': 'Seoul', 'zh-Hans': '首尔'}},
        ],
        'stops': [
          {
            'id': 'gyeongbokgung',
            'order': 500,
            'region': 'seoul',
            'name': {'ko': '경복궁', 'en': 'Gyeongbokgung', 'zh-Hans': '景福宫'},
            'tag': {'en': "Joseon's main royal palace"},
            'blurb': {'en': 'Built in 1395.'},
            'city': {'en': 'Seoul'},
            'illustration': 'stops/gyeongbokgung.svg',
            'addedInPack': 1,
          },
        ],
      });
      final s = c.byId('gyeongbokgung')!;
      expect(s.regionId, 'seoul');
      expect(s.name['ko'], '경복궁');
      expect(s.illustration, 'stops/gyeongbokgung.svg');
      expect(s.addedInPack, 1);
      expect(c.regionOf(s)!.name['zh-Hans'], '首尔');
    });
  });

  group('TripProgress', () {
    test('start = 첫 정거장, 회차 0, 기록 없음', () {
      final t = TripProgress.start('incheon');
      expect((t.currentStopId, t.roundNo, t.completedAt), ('incheon', 0, null));
      expect(t.records, isEmpty);
    });

    test('reachedStopIds = 별이 있는 정거장 + 현재 정거장', () {
      final now = DateTime.utc(2026, 10, 21);
      final t = TripProgress(
        currentStopId: 'c',
        roundNo: 3,
        records: {
          'a': StopRecord(bestStars: 2, firstSeenAt: now),
          'b': StopRecord(bestStars: 0, firstSeenAt: now), // 들르지 않은 새 정거장
        },
      );
      expect(t.reachedStopIds, {'a', 'c'});
    });
  });
}
