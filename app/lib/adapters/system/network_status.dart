import 'package:flutter/services.dart';
import 'package:ganpan_core/ganpan_core.dart';

/// Android ConnectivityManager로 지금 연결 종류(MainActivity의 `ganpan/network` 채널). 실패하면 none으로 본다.
final class ChannelNetworkStatus implements NetworkStatus {
  const ChannelNetworkStatus();

  static const _channel = MethodChannel('ganpan/network');

  @override
  Future<NetworkKind> current() async {
    try {
      return switch (await _channel.invokeMethod<String>('kind')) {
        'wifi' => NetworkKind.wifi,
        'cellular' => NetworkKind.cellular,
        _ => NetworkKind.none,
      };
    } on PlatformException {
      return NetworkKind.none;
    } on MissingPluginException {
      return NetworkKind.none;
    }
  }
}
