import '../common/json_read.dart';
import '../common/locale_pick.dart';
import 'translation.dart';

enum MatchType { category, brand, exact }

enum EntrySource { curated, llm, user }

enum ReviewStatus { reviewed, unreviewed }

/// 팩에 미리 만든 음성 파일(팩 상대 경로, 설계서 15장 1단계).
final class EntryAudio {
  const EntryAudio({this.keyword, this.sentence});

  final String? keyword;
  final String? sentence;

  Map<String, Object?> toJson() => {'keyword': keyword, 'sentence': sentence};

  @override
  bool operator ==(Object other) => other is EntryAudio && other.keyword == keyword && other.sentence == sentence;

  @override
  int get hashCode => Object.hash(keyword, sentence);
}

/// 사전 항목 = 카드 1장(PRD 7.1).
final class SignEntry {
  const SignEntry({
    required this.id,
    required this.keyword,
    this.aliases = const [],
    required this.matchType,
    required this.categoryId,
    required this.romanization,
    this.pronunciation,
    this.stopId,
    this.basic = false,
    required this.sentenceKo,
    required this.translations,
    this.imageIds = const [],
    this.related = const [],
    this.speechText,
    this.audio,
    this.source = EntrySource.curated,
    this.reviewStatus = ReviewStatus.reviewed,
    this.updatedInPack,
  });

  factory SignEntry.fromJson(Map<String, Object?> json) {
    final j = JsonRead(json);
    final tr = j.obj('translations');
    final audio = j.optObj('audio');
    return SignEntry(
      id: j.req('id'),
      keyword: j.req('keyword'),
      aliases: j.strings('aliases', required: false),
      matchType: j.enumOf('matchType', MatchType.values),
      categoryId: j.req('category'),
      romanization: j.req('romanization'),
      pronunciation: j.opt('pronunciation'),
      stopId: j.opt('stop'),
      basic: j.opt<bool>('basic') ?? false,
      sentenceKo: j.req('sentenceKo'),
      translations: Map.unmodifiable({
        for (final MapEntry(:key, :value) in tr.entries)
          key: value is Map
              ? Translation.fromJson(value.cast<String, Object?>())
              : throw FormatException("translations.$key는 객체여야 한다", json),
      }),
      imageIds: j.strings('imageIds', required: false),
      related: j.strings('related', required: false),
      speechText: j.opt('speechText'),
      audio: audio == null
          ? null
          : EntryAudio(
              keyword: JsonRead(audio).opt('keyword'),
              sentence: JsonRead(audio).opt('sentence'),
            ),
      source: j.enumOf('source', EntrySource.values, orElse: EntrySource.curated),
      reviewStatus: j.enumOf('reviewStatus', ReviewStatus.values, orElse: ReviewStatus.reviewed),
      updatedInPack: j.opt('updatedInPack'),
    );
  }

  /// 영문 슬러그. 팩 사이에서 바뀌지 않는다.
  final String id;

  /// 한글 키워드(브랜드는 라틴 포함 가능).
  final String keyword;

  /// 한글 별칭 또는 브랜드 원문.
  final List<String> aliases;
  final MatchType matchType;

  /// CategoryCatalog의 id(팩 데이터).
  final String categoryId;
  final String romanization;

  /// 실제 발음(표기와 다를 때만). 예: "약꾹"
  final String? pronunciation;

  /// 지역 카드면 정거장 id(설계서 3.10).
  final String? stopId;

  /// 기본 표지(PRD FR-ONBOARD-04).
  final bool basic;
  final String sentenceKo;

  /// BCP-47 태그 → 번역.
  final Map<String, Translation> translations;
  final List<String> imageIds;

  /// 비슷한 간판으로 먼저 보여줄 항목 id(큐레이션).
  final List<String> related;

  /// 키워드를 읽을 때 쓸 문장(라틴·숫자가 섞인 브랜드용). 예: GS25 → "지에스 이십오"
  final String? speechText;
  final EntryAudio? audio;
  final EntrySource source;
  final ReviewStatus reviewStatus;
  final int? updatedInPack;

  /// 대체 순서: 정확한 태그 → 언어 부분만 → en(설계서 9장).
  Translation translationFor(String localeTag) => pickByLocale(translations, localeTag)!;

  Map<String, Object?> toJson() => {
        'id': id,
        'keyword': keyword,
        'aliases': aliases,
        'matchType': matchType.name,
        'category': categoryId,
        'romanization': romanization,
        'pronunciation': pronunciation,
        'stop': stopId,
        'basic': basic,
        'sentenceKo': sentenceKo,
        'translations': {for (final e in translations.entries) e.key: e.value.toJson()},
        'imageIds': imageIds,
        'related': related,
        'speechText': speechText,
        'audio': audio?.toJson(),
        'source': source.name,
        'reviewStatus': reviewStatus.name,
        'updatedInPack': updatedInPack,
      };

  @override
  String toString() => 'SignEntry($id, $keyword)';
}
