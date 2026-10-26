import 'package:ganpan_core/ganpan_core.dart';
import 'package:test/test.dart';

import '../../builders/builders.dart';

Category _cat(String id, int order, {String light = '#00A84D', String dark = '#2EC16F', Map<String, String>? name}) =>
    Category(
      id: id,
      order: order,
      name: name ?? {'en': id, 'zh-Hans': id},
      kind: CategoryKind.place,
      essential: false,
      light: Rgb.fromHex(light),
      dark: Rgb.fromHex(dark),
    );

const _tr = {
  'en': Translation(label: 'a', meaning: 'b', sentence: 'c'),
  'zh-Hans': Translation(label: 'a', meaning: 'b', sentence: 'c'),
};

Stop _stop(String id, int order, {String region = 'seoul', String? ill = 'stops/x.svg'}) => Stop(
      id: id,
      order: order,
      regionId: region,
      name: {'ko': id, 'en': id, 'zh-Hans': id},
      illustration: ill,
    );

List<PackIssue> _validate({
  List<SignEntry>? entries,
  List<Category>? categories,
  List<Stop>? stops,
  Set<String>? imageIds,
  List<ImageAsset>? images,
}) =>
    PackValidator.validate(
      entries: entries ?? [SignEntryBuilder().id('a').category('food').translations(_tr).build()],
      categories: categories ?? [_cat('food', 300)],
      regions: const [Region(id: 'seoul', order: 200, name: {'en': 'Seoul', 'zh-Hans': '首尔'})],
      stops: stops ?? [_stop('myeongdong', 300)],
      imageIds: imageIds,
      images: images,
      locales: const ['en', 'zh-Hans'],
    );

List<String> _errors(List<PackIssue> issues) =>
    [for (final i in issues) if (i.level == IssueLevel.error) i.message];

void main() {
  test('올바른 팩은 오류 없음', () => expect(_errors(_validate()), isEmpty));

  group('사진 라이선스(AC-24, 앱이 내려받은 팩에도)', () {
    ImageAsset img(String license, {ImageSource source = ImageSource.cc, String? attribution = 'Photo by A, CC BY 4.0'}) =>
        ImageAsset(id: 'img_a_1', source: source, license: license, attribution: attribution, path: 'images/a.webp');

    test('허용 라이선스는 통과', () {
      expect(_errors(_validate(images: [img('CC-BY-4.0'), img('own', source: ImageSource.own, attribution: null)])), isEmpty);
    });
    test('NC·ND·모르는 라이선스는 오류', () {
      for (final l in ['CC-BY-NC-4.0', 'CC-BY-ND-4.0', 'CC-BY-NC-SA-2.0', 'GFDL']) {
        expect(_errors(_validate(images: [img(l)])), contains(contains('허용 목록')), reason: l);
      }
    });
    test('그린 간판·AI 생성 이미지는 오류 없이 경고(임시, 실사진으로 바꿀 것)', () {
      for (final src in [ImageSource.drawn, ImageSource.ai]) {
        final issues = _validate(images: [img('own', source: src, attribution: null)]);
        expect(_errors(issues), isEmpty, reason: '$src');
        expect(issues.where((i) => i.level == IssueLevel.warning).map((i) => i.message), contains(contains('실사진')),
            reason: '$src');
      }
    });
    test('간판 글자를 바꾼 실사진(edited)은 저작자 표시가 있어야 하고, 있으면 경고만', () {
      final ok = _validate(images: [img('CC0-1.0', source: ImageSource.edited)]);
      expect(_errors(ok), isEmpty);
      expect(ok.where((i) => i.level == IssueLevel.warning).map((i) => i.message), contains(contains('글자를 바꾼')));
      expect(_errors(_validate(images: [img('CC0-1.0', source: ImageSource.edited, attribution: null)])), contains(contains('저작자')));
    });
    test('cc 사진은 저작자 표시가 있어야 하고, user 출처는 팩에 못 넣는다', () {
      expect(_errors(_validate(images: [img('CC-BY-4.0', attribution: ' ')])), contains(contains('저작자')));
      expect(_errors(_validate(images: [img('own', source: ImageSource.user)])), contains(contains('user')));
    });
  });

  group('색 대비(AC-61)', () {
    test('Rgb.contrast: 흰색 대 검정 21, 같은 색 1', () {
      expect(const Rgb(0, 0, 0).contrast(const Rgb(255, 255, 255)), closeTo(21, .01));
      expect(const Rgb(9, 9, 9).contrast(const Rgb(9, 9, 9)), 1);
    });

    test('라이트 색이 #FFFFFF 위 3:1 미만이면 오류', () {
      expect(_errors(_validate(categories: [_cat('food', 300, light: '#EF7C1C')])), contains(contains('대비')));
    });

    test('다크 색이 #1F2748 위 3:1 미만이면 오류', () {
      expect(_errors(_validate(categories: [_cat('food', 300, dark: '#3D4874')])), contains(contains('대비')));
    });

    test('조정한 MVP 색(food #E97310, medical #009FD6)은 통과', () {
      expect(
          _errors(_validate(categories: [
            _cat('food', 300, light: '#E97310', dark: '#F59A4A'),
            _cat('medical', 400, light: '#009FD6', dark: '#3DC0EE'),
          ])),
          isEmpty);
    });
  });

  group('카테고리', () {
    test('id·order 중복', () {
      final e = _errors(_validate(categories: [_cat('food', 300), _cat('food', 300)]));
      expect(e, contains(contains("id 'food'")));
      expect(e, contains(contains('order 300')));
    });

    test('지원 로케일 이름 누락', () {
      expect(_errors(_validate(categories: [_cat('food', 300, name: {'en': 'Food'})])), contains(contains('zh-Hans')));
    });

    test('없는 카테고리를 가리키는 항목(AC-61)', () {
      final e = _errors(_validate(entries: [SignEntryBuilder().id('a').category('shopping').translations(_tr).build()]));
      expect(e, contains(contains("'shopping'")));
    });
  });

  group('항목', () {
    test('id 중복, 번역 누락', () {
      final e = _errors(_validate(entries: [
        SignEntryBuilder().id('a').category('food').translations(_tr).build(),
        SignEntryBuilder().id('a').category('food').build(), // en만
      ]));
      expect(e, contains(contains('중복')));
      expect(e, contains(contains('zh-Hans')));
    });

    test('related·stop이 없는 id를 가리킴', () {
      final e = _errors(_validate(entries: [
        SignEntryBuilder().id('a').category('food').translations(_tr).related(['nope']).stop('nowhere').build(),
      ]));
      expect(e, contains(contains("'nope'")));
      expect(e, contains(contains("'nowhere'")));
    });

    test('사진 id가 images에 없음', () {
      final e = _errors(_validate(
        entries: [SignEntryBuilder().id('a').category('food').translations(_tr).images(['img_x']).build()],
        imageIds: {'img_y'},
      ));
      expect(e, contains(contains("'img_x'")));
    });
  });

  group('정거장', () {
    test('id·order 중복, 없는 지역', () {
      final e = _errors(_validate(stops: [_stop('a', 100), _stop('a', 100), _stop('b', 200, region: 'mars')]));
      expect(e, contains(contains("id 'a'")));
      expect(e, contains(contains('order 100')));
      expect(e, contains(contains("'mars'")));
    });

    test('그림이 없으면 경고(지역 기본 그림으로 대체, FR-ROUTE-14)', () {
      final issues = _validate(stops: [_stop('a', 100, ill: null)]);
      expect(_errors(issues), isEmpty);
      expect(issues.where((i) => i.level == IssueLevel.warning).map((i) => i.message), contains(contains('그림')));
    });

    test('지역 카드가 3장이 아니면 경고(PRD O-16 결정 전)', () {
      final issues = _validate(
        entries: [SignEntryBuilder().id('l1').category('food').translations(_tr).stop('myeongdong').build()],
      );
      expect(issues.where((i) => i.level == IssueLevel.warning).map((i) => i.message), contains(contains('지역 카드')));
    });
  });
}
