import '../../domain/common/lru.dart';
import '../../domain/matching/normalizer.dart';
import '../ports/text_translator.dart';

/// 줄 하나 기계 번역(PRD FR-MT-01·04). 정규화 글자 + 언어로 LRU(500). 번역이 없거나(모델 없음) 실패하면
/// null이고 캐시하지 않는다(다음 안정 때 다시). 한 프레임에서 새로 번역하는 줄은 [perFrame]개까지.
final class TranslateLine {
  TranslateLine(this._translator, {int capacity = 500, this.perFrame = 10}) : _cache = Lru(capacity);

  final TextTranslator _translator;
  final Lru<(String, String), Future<String?>> _cache;
  final int perFrame;
  int _started = 0;

  /// 새 프레임의 번역 한도를 되돌린다.
  void newFrame() => _started = 0;

  /// [force]면 프레임 한도를 무시한다(일시정지 프레임은 줄 수 제한 없음, FR-CAM-07).
  Future<String?> call(String raw, String lang, {bool force = false}) {
    final key = (Normalizer.brandKey(raw), lang);
    final hit = _cache[key];
    if (hit != null) return hit;
    if (!force && _started >= perFrame) return Future.value();
    _started++;
    final f = _translator.translate(raw, lang).then<String?>((v) => v, onError: (Object _) => null);
    _cache[key] = f;
    f.then((v) {
      if (v == null) _cache.remove(key);
    });
    return f;
  }

  void clear() => _cache.clear();
}

/// 번역 모델 준비(PRD FR-MT-02·03). 이미 있으면 그대로, 없으면 받는다. 실패해도 예외 없이 missing.
final class EnsureTranslationModel {
  const EnsureTranslationModel(this._translator);

  final TextTranslator _translator;

  Future<ModelState> call(String lang, {bool wifiOnly = false}) async {
    try {
      if (await _translator.modelState(lang) == ModelState.ready) return ModelState.ready;
      return await _translator.download(lang, wifiOnly: wifiOnly);
    } catch (_) {
      return ModelState.missing;
    }
  }
}
