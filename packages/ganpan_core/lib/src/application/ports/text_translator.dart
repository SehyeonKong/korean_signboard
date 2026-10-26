/// 번역 모델 상태(ko와 대상 언어 모델이 둘 다 있어야 ready).
enum ModelState { ready, missing, downloading }

/// 온디바이스 기계 번역(설계서 4, 6.9). 원문은 늘 한국어, 대상은 BCP-47 언어 코드('en', 'zh').
abstract interface class TextTranslator {
  Future<ModelState> modelState(String targetLang);

  /// 모델을 받는다. 실패하면 missing.
  Future<ModelState> download(String targetLang, {bool wifiOnly = false});

  /// 모델이 없으면 null(예외 대신). 빈 문자열은 빈 문자열.
  Future<String?> translate(String ko, String targetLang);

  Future<void> deleteModel(String targetLang);

  /// 번역기를 닫는다(모델은 남는다). Camera 화면을 떠날 때.
  Future<void> close();
}
