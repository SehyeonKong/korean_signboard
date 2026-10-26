import 'package:ganpan_core/ganpan_core.dart';

/// 고정 표로 번역하는 가짜(설계서 6.9 계약). 표에 없는 글자는 '[lang] 원문'.
final class TableTranslator implements TextTranslator {
  TableTranslator({Map<(String, String), String> table = const {}, Set<String> models = const {}})
      : _table = table,
        _models = {...models};

  final Map<(String, String), String> _table;
  final Set<String> _models;
  final calls = <String>[];
  bool failDownload = false;
  bool throwOnTranslate = false;
  int closed = 0;

  @override
  Future<ModelState> modelState(String targetLang) async =>
      _models.contains(targetLang) ? ModelState.ready : ModelState.missing;

  @override
  Future<ModelState> download(String targetLang, {bool wifiOnly = false}) async {
    if (failDownload) return ModelState.missing;
    _models.add(targetLang);
    return ModelState.ready;
  }

  @override
  Future<String?> translate(String ko, String targetLang) async {
    calls.add(ko);
    if (throwOnTranslate) throw StateError('mt');
    if (!_models.contains(targetLang)) return null;
    if (ko.isEmpty) return '';
    return _table[(ko, targetLang)] ?? '[$targetLang] $ko';
  }

  @override
  Future<void> deleteModel(String targetLang) async => _models.remove(targetLang);

  @override
  Future<void> close() async => closed++;
}
