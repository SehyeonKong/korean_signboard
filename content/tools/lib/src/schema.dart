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
  static const categoryOptional = {'brand'};
  static const categoryKinds = {'place', 'sign'};

  static const imageRequired = {'id', 'file', 'source', 'license'};
  static const imageOptional = {'author', 'sourceUrl', 'keywordBox', 'attribution'};
  /// drawn = 실사진 전 임시 그린 간판(라이선스 own, PRD 9.2 v0.11).
  /// ai = 생성형 AI로 만든 임시 간판 이미지(라이선스 own, tool/ai_signs.py).
  static const imageSources = {'cc', 'own', 'drawn', 'ai', 'edited'};

  /// 허용 라이선스(설계서 3.7) → 표시 이름. PD = 퍼블릭 도메인.
  static const licenses = {
    'CC0-1.0': 'CC0 1.0',
    'CC-BY-2.0': 'CC BY 2.0',
    'CC-BY-3.0': 'CC BY 3.0',
    'CC-BY-4.0': 'CC BY 4.0',
    'CC-BY-SA-2.0': 'CC BY-SA 2.0',
    'CC-BY-SA-3.0': 'CC BY-SA 3.0',
    'CC-BY-SA-4.0': 'CC BY-SA 4.0',
    'PD': 'Public domain',
    'own': 'own photo',
  };

  static final slug = RegExp(r'^[a-z0-9]+(_[a-z0-9]+)*$');
  static final hexColor = RegExp(r'^#[0-9A-Fa-f]{6}$');
}
