import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'bootstrap.dart';
import 'ui/app.dart';

void main() {
  runApp(ProviderScope(overrides: bootstrap(), child: const GanpanApp()));
}
