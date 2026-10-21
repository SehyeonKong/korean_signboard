import '../contracts/study_repository_contract.dart';
import 'in_memory_study_repository.dart';

void main() => studyRepositoryContract('InMemoryStudyRepository', () async => InMemoryStudyRepository());
