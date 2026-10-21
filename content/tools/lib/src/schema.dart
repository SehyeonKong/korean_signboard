/// 콘텐츠 원본 YAML 스키마(PRD 7.1·7.1b, 설계서 12장).
abstract final class Schema {
  /// 번역과 카테고리 이름이 반드시 있어야 하는 로케일(PRD FR-I18N).
  static const locales = ['en', 'zh-Hans'];

  static const entryRequired = {
    'id',
    'keyword',
    'aliases',
    'matchType',
    'category',
    'romanization',
    'sentenceKo',
    'translations',
    'images',
    'reviewStatus',
  };
  static const entryOptional = {
    'pronunciation',
    'stop',
    'basic',
    'related',
    'speechText',
    'source',
  };

  static const matchTypes = {'category', 'brand', 'exact'};
  static const reviewStatuses = {'reviewed', 'unreviewed'};
  static const sources = {'curated', 'llm', 'user'};
  static const translationFields = ['label', 'meaning', 'sentence'];
  static const labelMaxWords = 3;

  static const categoryRequired = {'id', 'order', 'kind', 'essential', 'name', 'color'};
  static const categoryKinds = {'place', 'sign'};

  static final slug = RegExp(r'^[a-z0-9]+(_[a-z0-9]+)*$');
  static final hexColor = RegExp(r'^#[0-9A-Fa-f]{6}$');
}
