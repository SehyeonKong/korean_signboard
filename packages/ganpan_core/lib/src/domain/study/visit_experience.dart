/// 한국 방문 경험(PRD FR-ONBOARD). 답이 없으면 once로 동작한다.
enum VisitExperience { first, once, repeat }

/// 첫 실행 안내 완료 시각과 방문 경험(PRD 7.3 profile).
final class Profile {
  const Profile({this.visit, this.onboardedAt});

  final VisitExperience? visit;
  final DateTime? onboardedAt;

  VisitExperience get effectiveVisit => visit ?? VisitExperience.once;

  @override
  bool operator ==(Object other) => other is Profile && other.visit == visit && other.onboardedAt == onboardedAt;

  @override
  int get hashCode => Object.hash(visit, onboardedAt);

  @override
  String toString() => 'Profile(${visit?.name}, $onboardedAt)';
}
