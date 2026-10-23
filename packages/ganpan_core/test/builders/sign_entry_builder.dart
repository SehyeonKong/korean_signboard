import 'package:ganpan_core/ganpan_core.dart';

/// 기본값이 채워진 SignEntry. 필요한 필드만 바꾼다.
final class SignEntryBuilder {
  String _id = 'bunsik';
  String _keyword = '분식';
  List<String> _aliases = const [];
  MatchType _matchType = MatchType.category;
  String _categoryId = 'food';
  String? _stopId;
  bool _basic = false;
  List<String> _imageIds = const [];
  List<String> _related = const [];
  String? _speechText;
  Map<String, Translation> _translations = const {
    'en': Translation(label: 'Snack bar', meaning: 'Snack bar.', sentence: 'One to go, please.'),
  };

  SignEntryBuilder id(String v) => this.._id = v;
  SignEntryBuilder keyword(String v) => this.._keyword = v;
  SignEntryBuilder aliases(List<String> v) => this.._aliases = v;
  SignEntryBuilder matchType(MatchType v) => this.._matchType = v;
  SignEntryBuilder category(String v) => this.._categoryId = v;
  SignEntryBuilder stop(String? v) => this.._stopId = v;
  SignEntryBuilder basic([bool v = true]) => this.._basic = v;
  SignEntryBuilder images(List<String> v) => this.._imageIds = v;
  SignEntryBuilder related(List<String> v) => this.._related = v;
  SignEntryBuilder speechText(String? v) => this.._speechText = v;
  SignEntryBuilder translations(Map<String, Translation> v) => this.._translations = v;

  SignEntry build() => SignEntry(
        id: _id,
        keyword: _keyword,
        aliases: _aliases,
        matchType: _matchType,
        categoryId: _categoryId,
        romanization: _id,
        stopId: _stopId,
        basic: _basic,
        sentenceKo: '$_keyword 어디예요?',
        translations: _translations,
        imageIds: _imageIds,
        related: _related,
        speechText: _speechText,
      );
}
