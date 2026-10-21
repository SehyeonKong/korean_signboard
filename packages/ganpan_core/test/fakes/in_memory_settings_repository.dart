import 'package:ganpan_core/ganpan_core.dart';

final class InMemorySettingsRepository implements SettingsRepository {
  Settings _s = const Settings();

  @override
  Future<Settings> load() async => _s;

  @override
  Future<void> save(Settings s) async => _s = s;
}
