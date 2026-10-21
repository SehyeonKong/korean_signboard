import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:ganpan/ui/camera/camera_feed.dart';

/// 열고 닫은 기록을 남기는 가짜 피드. [gate]를 주면 open이 그 Future를 기다린다.
final class FakeCameraFeed implements CameraFeed {
  FakeCameraFeed(this.log, {this.fail = false, this.gate});

  final List<String> log;
  final bool fail;
  final Future<void>? gate;

  @override
  Future<void> open() async {
    log.add('open');
    if (gate != null) await gate;
    if (fail) throw StateError('no camera');
  }

  @override
  Widget preview() => const SizedBox.expand(key: ValueKey('fake-preview'));

  @override
  Future<void> close() async => log.add('close');
}

/// 팩토리가 만든 피드마다 같은 [log]에 기록한다. [failNext]·[gateNext]는 다음 피드 하나에만 적용.
final class FakeCameraFeeds {
  final log = <String>[];
  int created = 0;
  bool failNext = false;
  Completer<void>? gateNext;

  CameraFeed call() {
    created++;
    final feed = FakeCameraFeed(log, fail: failNext, gate: gateNext?.future);
    failNext = false;
    gateNext = null;
    return feed;
  }
}
