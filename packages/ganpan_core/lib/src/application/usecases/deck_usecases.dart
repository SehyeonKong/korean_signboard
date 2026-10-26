import 'dart:typed_data';

import '../../domain/deck/deck_records.dart';
import '../../domain/dictionary/image_asset.dart';
import '../../domain/study/study_card.dart';
import '../ports/image_store.dart';
import '../ports/study_repository.dart';
import '../ports/system.dart';

/// added = My Street에 새로 들어감, photoAdded = 이미 있어서 사진만 붙임(FR-DECK-04),
/// alreadyInDeck = 이미 있고 사진도 없음.
enum AddResult { added, photoAdded, alreadyInDeck }

/// 카메라에서 덱에 추가(설계서 5장, FR-DECK-03·04, FR-QUIZ-04).
/// 사진 파일을 먼저 쓰고 DB는 한 트랜잭션으로 바꾼다. DB가 실패하면 파일을 지운다.
final class AddSignToDeck {
  const AddSignToDeck({required this.study, required this.images, required this.clock});

  final StudyRepository study;
  final ImageStore images;
  final Clock clock;

  /// [keywordBox]: 크롭 사진 안의 키워드 위치. [fromQuizWrong]: 퀴즈에서 틀린 뒤 추가 → 다음 회차 맨 앞.
  Future<AddResult> call(String entryId, {Uint8List? jpeg, NormRect? keywordBox, bool fromQuizWrong = false}) async {
    final now = clock.now();
    final saved = jpeg == null ? null : await images.saveUserCrop(jpeg);
    final asset = saved == null
        ? null
        : ImageAsset(id: saved.id, source: ImageSource.user, path: saved.path, keywordBox: keywordBox);
    try {
      return await study.transaction(() async {
        final card = await study.card(entryId) ?? StudyCard.absent(entryId);
        // 덱에서 뺐던 카드를 다시 추가하면 복원(FR-DECK-06)이라 added로 본다.
        final already = card.streetAddedAt != null && card.inDeck;
        if (asset != null) {
          await study.putUserImage(asset);
          await study.addCardImage(CardImage(entryId: entryId, imageId: asset.id, addedAt: now));
        }
        if (!already) {
          await study.upsertCard(card.copyWith(inDeck: true, streetAddedAt: () => card.streetAddedAt ?? now, updatedAt: now));
        }
        if (already) return asset == null ? AddResult.alreadyInDeck : AddResult.photoAdded;
        if (fromQuizWrong) await study.addPriority(entryId, now);
        return AddResult.added;
      });
    } catch (_) {
      if (asset != null) await images.delete(asset.id);
      rethrow;
    }
  }
}

/// 덱에서 빼기·되돌리기(FR-DECK-06). 복습 기록과 상태는 그대로 둔다.
final class SetInDeck {
  const SetInDeck({required this.study, required this.clock});

  final StudyRepository study;
  final Clock clock;

  Future<void> call(String entryId, {required bool inDeck}) => study.transaction(() async {
        final card = await study.card(entryId) ?? StudyCard.absent(entryId);
        if (card.inDeck == inDeck) return;
        await study.upsertCard(card.copyWith(inDeck: inDeck, updatedAt: clock.now()));
      });
}

/// 카드에서 사용자 사진 하나 지우기(덱 카드 상세). 다른 곳이 같은 사진을 쓰지 않으면 파일도 지운다.
final class RemoveCardPhoto {
  const RemoveCardPhoto({required this.study, required this.images});

  final StudyRepository study;
  final ImageStore images;

  Future<void> call(String entryId, String imageId) async {
    final orphan = await study.transaction(() async {
      await study.removeCardImage(entryId, imageId);
      final usedByCard = (await study.allCardImages()).values.any((l) => l.any((i) => i.imageId == imageId));
      final usedByUnknown = (await study.unknowns()).any((u) => u.imageId == imageId);
      if (usedByCard || usedByUnknown) return false;
      await study.deleteUserImage(imageId);
      return true;
    });
    if (orphan) await images.delete(imageId);
  }
}
