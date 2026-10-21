/// 카드 = SignEntry 1개에 대한 사용자 상태(설계서 3.3).
/// 행은 지연 생성한다: 처음 채점·☆·덱에서 빼기·카메라 추가 때. 행이 없으면 [StudyCard.absent]로 본다.
/// (Flutter의 Card 위젯과 이름이 겹치지 않게 StudyCard라 부른다.)
final class StudyCard {
  const StudyCard({
    required this.entryId,
    this.favorite = false,
    this.inDeck = true,
    this.archived = false,
    this.streetAddedAt,
    required this.updatedAt,
  });

  /// 행이 없는 entry의 기본값.
  factory StudyCard.absent(String entryId) => StudyCard(entryId: entryId, updatedAt: _epoch);

  static final _epoch = DateTime.utc(1970);

  final String entryId;
  final bool favorite;

  /// false = 사용자가 덱에서 뺌(FR-DECK-06).
  final bool inDeck;

  /// true = 콘텐츠 팩에서 사라진 entry(FR-CONTENT-04).
  final bool archived;

  /// 카메라에서 덱에 추가한 시각. null이 아니면 My Street에 속한다.
  final DateTime? streetAddedAt;
  final DateTime updatedAt;

  bool get studyable => inDeck && !archived;

  StudyCard copyWith({
    bool? favorite,
    bool? inDeck,
    bool? archived,
    DateTime? Function()? streetAddedAt,
    required DateTime updatedAt,
  }) =>
      StudyCard(
        entryId: entryId,
        favorite: favorite ?? this.favorite,
        inDeck: inDeck ?? this.inDeck,
        archived: archived ?? this.archived,
        streetAddedAt: streetAddedAt == null ? this.streetAddedAt : streetAddedAt(),
        updatedAt: updatedAt,
      );

  @override
  bool operator ==(Object other) =>
      other is StudyCard &&
      other.entryId == entryId &&
      other.favorite == favorite &&
      other.inDeck == inDeck &&
      other.archived == archived &&
      other.streetAddedAt == streetAddedAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(entryId, favorite, inDeck, archived, streetAddedAt, updatedAt);
}
