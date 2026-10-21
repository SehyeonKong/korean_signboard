import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../providers.dart';

/// 정거장 하나를 그리는 데 필요한 것(이름·번호·그림 SVG).
final class StopView {
  const StopView({required this.stop, required this.no, required this.region, required this.svg});

  final Stop stop;

  /// 표시 번호(Stop 01, 02 …).
  final int no;
  final Region? region;

  /// 선화 SVG(currentColor). 없으면 null → 지역 기본 그림/깃발.
  final String? svg;
}

final stopViewProvider = FutureProvider.family<StopView?, String>((ref, stopId) async {
  final stops = await ref.watch(dictionaryProvider).stops();
  final stop = stops.byId(stopId);
  if (stop == null) return null;
  final ill = stop.illustration;
  return StopView(
    stop: stop,
    no: stops.displayNo(stopId)!,
    region: stops.regionOf(stop),
    svg: ill == null ? null : await ref.watch(packTextProvider)(ill),
  );
});
