import 'dart:io';

import 'package:flutter/widgets.dart';

/// 팩 사진 위치(asset 키 또는 내려받은 파일 경로) → ImageProvider.
ImageProvider packImage(String location) =>
    location.startsWith('assets/') ? AssetImage(location) : FileImage(File(location)) as ImageProvider;
