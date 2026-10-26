/// 카드에 붙인 사진(PRD 7.3 card_images). 카드 1 : 사진 N.
final class CardImage {
  const CardImage({required this.entryId, required this.imageId, required this.addedAt});

  final String entryId;
  final String imageId;
  final DateTime addedAt;

  @override
  bool operator ==(Object other) =>
      other is CardImage && other.entryId == entryId && other.imageId == imageId && other.addedAt == addedAt;

  @override
  int get hashCode => Object.hash(entryId, imageId, addedAt);

  @override
  String toString() => 'CardImage($entryId, $imageId)';
}

/// 퀴즈 답 기록(PRD 7.3 quiz_logs). SRS에는 반영하지 않는 통계 전용(FR-QUIZ-04).
final class QuizLog {
  const QuizLog({required this.id, required this.entryId, required this.correct, required this.answeredAt});

  final String id;
  final String entryId;
  final bool correct;
  final DateTime answeredAt;

  @override
  bool operator ==(Object other) =>
      other is QuizLog &&
      other.id == id &&
      other.entryId == entryId &&
      other.correct == correct &&
      other.answeredAt == answeredAt;

  @override
  int get hashCode => Object.hash(id, entryId, correct, answeredAt);
}

/// 사전에 없는 간판(PRD 7.3 unknown_signs, FR-DECK-07). 기계 번역은 저장 당시 결과다.
final class UnknownSign {
  const UnknownSign({
    required this.id,
    required this.rawText,
    required this.normalized,
    this.machineTranslation,
    this.mtLocale,
    this.imageId,
    required this.savedAt,
    this.matchedEntryId,
  });

  final String id;
  final String rawText;

  /// `Normalizer.brandKey(rawText)`. 같은 간판을 두 번 저장하지 않는 데 쓴다.
  final String normalized;
  final String? machineTranslation;
  final String? mtLocale;
  final String? imageId;
  final DateTime savedAt;

  /// 팩 갱신 뒤 다시 매칭되면 그 항목 id(Unknown 탭 배지).
  final String? matchedEntryId;

  UnknownSign copyWith({String? Function()? imageId, String? Function()? matchedEntryId}) => UnknownSign(
        id: id,
        rawText: rawText,
        normalized: normalized,
        machineTranslation: machineTranslation,
        mtLocale: mtLocale,
        imageId: imageId == null ? this.imageId : imageId(),
        savedAt: savedAt,
        matchedEntryId: matchedEntryId == null ? this.matchedEntryId : matchedEntryId(),
      );

  @override
  bool operator ==(Object other) =>
      other is UnknownSign &&
      other.id == id &&
      other.rawText == rawText &&
      other.normalized == normalized &&
      other.machineTranslation == machineTranslation &&
      other.mtLocale == mtLocale &&
      other.imageId == imageId &&
      other.savedAt == savedAt &&
      other.matchedEntryId == matchedEntryId;

  @override
  int get hashCode =>
      Object.hash(id, rawText, normalized, machineTranslation, mtLocale, imageId, savedAt, matchedEntryId);

  @override
  String toString() => 'UnknownSign($id, $rawText → $matchedEntryId)';
}

/// 사용자 사진 파일 하나(백업 예산 계산용, 설계서 3.8).
final class StoredFile {
  const StoredFile({required this.id, required this.sizeBytes, required this.addedAt, required this.inBackup});

  final String id;
  final int sizeBytes;
  final DateTime addedAt;

  /// true = `user_images/backup/`, false = `user_images/local/`.
  final bool inBackup;

  @override
  bool operator ==(Object other) =>
      other is StoredFile &&
      other.id == id &&
      other.sizeBytes == sizeBytes &&
      other.addedAt == addedAt &&
      other.inBackup == inBackup;

  @override
  int get hashCode => Object.hash(id, sizeBytes, addedAt, inBackup);

  @override
  String toString() => 'StoredFile($id, $sizeBytes B, ${inBackup ? 'backup' : 'local'})';
}
