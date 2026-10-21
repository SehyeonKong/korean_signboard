import 'dart:math';

import 'package:ganpan_core/ganpan_core.dart';
import 'package:uuid/uuid.dart';

final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now().toUtc();
}

final class UuidGenerator implements IdGenerator {
  UuidGenerator();

  final Uuid _uuid = const Uuid();

  @override
  String newId() => _uuid.v4();
}

final class DartRandomSource implements RandomSource {
  DartRandomSource([Random? random]) : _random = random ?? Random();

  final Random _random;

  @override
  int nextInt(int max) => _random.nextInt(max);
}
