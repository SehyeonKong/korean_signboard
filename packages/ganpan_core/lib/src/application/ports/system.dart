/// 시간, ID, 난수를 포트로 뺀다(설계서 1장 테스트 가능한 구조).
abstract interface class Clock {
  DateTime now();
}

abstract interface class IdGenerator {
  String newId();
}

abstract interface class RandomSource {
  /// 0 이상 [max] 미만의 정수.
  int nextInt(int max);
}
