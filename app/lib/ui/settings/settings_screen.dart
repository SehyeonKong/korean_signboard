import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../common/placeholder_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      PlaceholderScreen(title: AppLocalizations.of(context).tabSettings);
}
