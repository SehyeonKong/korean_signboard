import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'bootstrap.dart';
import 'ui/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized(); // bootstrap이 플러그인 객체를 만들기 전에
  runApp(ProviderScope(overrides: bootstrap(), child: const GanpanApp()));
}
