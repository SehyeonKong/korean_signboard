import '../../domain/study/study_card.dart';
import '../ports/study_repository.dart';
import '../ports/system.dart';

/// ☆ 토글. 카드 행이 없으면 만든다(지연 생성). 바뀐 값을 돌려준다.
final class ToggleFavorite {
  const ToggleFavorite({required this.study, required this.clock});

  final StudyRepository study;
  final Clock clock;

  Future<bool> call(String entryId) => study.transaction(() async {
        final card = await study.card(entryId) ?? StudyCard.absent(entryId);
        final next = card.copyWith(favorite: !card.favorite, updatedAt: clock.now());
        await study.upsertCard(next);
        return next.favorite;
      });
}
