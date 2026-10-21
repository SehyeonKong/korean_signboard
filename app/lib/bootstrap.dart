import 'package:flutter_riverpod/misc.dart';

import 'adapters/system/system_adapters.dart';
import 'ui/providers.dart';

/// 조립 지점(설계서 1장 의존성 주입). 포트의 실제 구현은 여기서만 만든다.
List<Override> bootstrap() => [
      clockProvider.overrideWithValue(const SystemClock()),
      idGeneratorProvider.overrideWithValue(UuidGenerator()),
      randomSourceProvider.overrideWithValue(DartRandomSource()),
    ];
