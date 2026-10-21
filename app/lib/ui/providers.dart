import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ganpan_core/ganpan_core.dart';

/// 포트·유스케이스 프로바이더. 기본값은 throw이고 실제 구현은 bootstrap.dart에서 주입한다
/// (테스트에서는 가짜로 덮어쓴다).
final clockProvider = Provider<Clock>((ref) => throw UnimplementedError('bootstrap에서 주입'));
final idGeneratorProvider =
    Provider<IdGenerator>((ref) => throw UnimplementedError('bootstrap에서 주입'));
final randomSourceProvider =
    Provider<RandomSource>((ref) => throw UnimplementedError('bootstrap에서 주입'));

/// 화면 테마(설계서 7.7). D23에 SettingsRepository의 Settings.themeMode로 바꾼다.
final themeModeProvider = Provider<ThemeMode>((ref) => ThemeMode.system);
