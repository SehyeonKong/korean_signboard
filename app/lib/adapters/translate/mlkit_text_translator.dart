import 'package:flutter/foundation.dart';
import 'package:ganpan_core/ganpan_core.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import '../../ui/common/perf_log.dart';

/// ML Kit 온디바이스 번역(설계서 6.9). 원문은 한국어, ko와 대상 언어 모델이 둘 다 있어야 ready.
/// 번역은 직렬 큐 하나로 처리하고, 번역기는 [close]까지만 둔다(모델은 남는다).
final class MlKitTextTranslator implements TextTranslator {
  MlKitTextTranslator([OnDeviceTranslatorModelManager? models]) : _models = models ?? OnDeviceTranslatorModelManager();

  static const _ko = 'ko';

  final OnDeviceTranslatorModelManager _models;
  final _translators = <String, OnDeviceTranslator>{};
  final _downloading = <String>{};
  final _ready = <String>{};
  Future<void> _queue = Future.value();

  static TranslateLanguage _lang(String bcp) => TranslateLanguage.values.firstWhere(
        (l) => l.bcpCode == bcp,
        orElse: () => throw ArgumentError.value(bcp, 'targetLang', '지원하지 않는 언어'),
      );

  @override
  Future<ModelState> modelState(String targetLang) async {
    if (_downloading.contains(targetLang)) return ModelState.downloading;
    final ok = await _models.isModelDownloaded(_ko) && await _models.isModelDownloaded(_lang(targetLang).bcpCode);
    ok ? _ready.add(targetLang) : _ready.remove(targetLang);
    return ok ? ModelState.ready : ModelState.missing;
  }

  @override
  Future<ModelState> download(String targetLang, {bool wifiOnly = false}) async {
    _downloading.add(targetLang);
    final sw = Stopwatch()..start();
    try {
      for (final code in [_ko, _lang(targetLang).bcpCode]) {
        if (!await _models.isModelDownloaded(code) && !await _models.downloadModel(code, isWifiRequired: wifiOnly)) {
          return ModelState.missing;
        }
      }
      perfLog('[mt] model ko+$targetLang ready in ${sw.elapsed.inSeconds}s');
      _ready.add(targetLang);
      return ModelState.ready;
    } catch (e) {
      debugPrint('[mt] model download failed: $e');
      return ModelState.missing;
    } finally {
      _downloading.remove(targetLang);
    }
  }

  @override
  Future<String?> translate(String ko, String targetLang) {
    if (ko.isEmpty) return Future.value('');
    final result = _queue.then((_) async {
      if (!_ready.contains(targetLang) && await modelState(targetLang) != ModelState.ready) return null;
      final t = _translators[targetLang] ??=
          OnDeviceTranslator(sourceLanguage: TranslateLanguage.korean, targetLanguage: _lang(targetLang));
      return t.translateText(ko);
    });
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  @override
  Future<void> deleteModel(String targetLang) async {
    _ready.remove(targetLang);
    await _translators.remove(targetLang)?.close();
    await _models.deleteModel(_lang(targetLang).bcpCode);
  }

  @override
  Future<void> close() async {
    final all = _translators.values.toList();
    _translators.clear();
    for (final t in all) {
      await t.close();
    }
  }
}
