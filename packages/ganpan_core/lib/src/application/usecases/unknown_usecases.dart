import 'dart:typed_data';

import '../../domain/deck/deck_records.dart';
import '../../domain/matching/normalizer.dart';
import '../ports/image_store.dart';
import '../ports/meaning_resolver.dart';
import '../ports/study_repository.dart';
import '../ports/system.dart';

/// saved = 새로 저장, photoAdded = 이미 있던 항목에 사진만 붙임, alreadySaved = 바뀐 것 없음.
enum SaveResult { saved, photoAdded, alreadySaved }

/// "Save for later"(FR-OVERLAY-06, FR-DECK-07). 같은 간판(정규화 글자)이 이미 있으면 새로 만들지 않고,
/// 사진이 없던 항목이면 사진만 붙인다.
final class SaveUnknownSign {
  const SaveUnknownSign({required this.study, required this.images, required this.clock, required this.ids});

  final StudyRepository study;
  final ImageStore images;
  final Clock clock;
  final IdGenerator ids;

  Future<({UnknownSign sign, SaveResult result})> call(String raw,
      {String? machineTranslation, String? mtLocale, Uint8List? jpeg}) async {
    final normalized = Normalizer.brandKey(raw);
    final existing = [for (final u in await study.unknowns()) if (u.normalized == normalized) u].firstOrNull;
    if (existing != null && (existing.imageId != null || jpeg == null)) {
      return (sign: existing, result: SaveResult.alreadySaved);
    }

    final asset = jpeg == null ? null : await images.saveUserCrop(jpeg);
    try {
      return await study.transaction(() async {
        if (asset != null) await study.putUserImage(asset);
        final sign = existing?.copyWith(imageId: () => asset?.id) ??
            UnknownSign(
              id: ids.newId(),
              rawText: raw.trim(),
              normalized: normalized,
              machineTranslation: machineTranslation,
              mtLocale: mtLocale,
              imageId: asset?.id,
              savedAt: clock.now(),
            );
        await study.putUnknown(sign);
        return (sign: sign, result: existing == null ? SaveResult.saved : SaveResult.photoAdded);
      });
    } catch (_) {
      if (asset != null) await images.delete(asset.id);
      rethrow;
    }
  }
}

/// 팩이 바뀐 뒤 미등록 간판을 다시 풀어 본다(FR-DECK-07, AC-23). 새로 매칭된 수를 돌려준다.
/// 팩에서 항목이 빠져 더는 안 풀리면 매칭 표시를 지운다.
final class RematchUnknowns {
  const RematchUnknowns({required this.study, required this.resolver});

  final StudyRepository study;
  final MeaningResolver resolver;

  Future<int> call() async {
    var gained = 0;
    for (final u in await study.unknowns()) {
      final id = (await resolver.resolve(u.rawText))?.entry.id;
      if (id == u.matchedEntryId) continue;
      if (u.matchedEntryId == null) gained++;
      await study.putUnknown(u.copyWith(matchedEntryId: () => id));
    }
    return gained;
  }
}

/// Unknown 탭에서 지우기. 사진도 함께 지운다.
final class DeleteUnknownSign {
  const DeleteUnknownSign({required this.study, required this.images});

  final StudyRepository study;
  final ImageStore images;

  Future<void> call(String id) async {
    final sign = [for (final u in await study.unknowns()) if (u.id == id) u].firstOrNull;
    if (sign == null) return;
    final imageId = sign.imageId;
    await study.transaction(() async {
      await study.deleteUnknown(id);
      if (imageId != null) await study.deleteUserImage(imageId);
    });
    if (imageId != null) await images.delete(imageId);
  }
}
