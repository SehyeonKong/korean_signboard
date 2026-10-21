import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// 아직 만들지 않은 탭 화면. M1부터 실제 화면으로 바꾼다.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(AppLocalizations.of(context).comingSoon)),
    );
  }
}
