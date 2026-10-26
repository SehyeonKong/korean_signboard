import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/app_version.dart';

void main() {
  test('kAppVersion은 pubspec version의 x.y.z와 같다', () {
    final line = File('pubspec.yaml').readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    expect(kAppVersion, line.split(':')[1].trim().split('+').first);
  });
}
