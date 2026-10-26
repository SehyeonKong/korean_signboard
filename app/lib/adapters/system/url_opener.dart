import 'package:flutter/services.dart';

/// https 링크를 기기 브라우저로(MainActivity `ganpan/system` 채널). 못 열면 false.
Future<bool> openUrlWithPlatform(String url) async {
  try {
    return await const MethodChannel('ganpan/system').invokeMethod<bool>('openUrl', {'url': url}) ?? false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}
