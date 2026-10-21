import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../common/placeholder_screen.dart';

class DeckScreen extends StatelessWidget {
  const DeckScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      PlaceholderScreen(title: AppLocalizations.of(context).tabDeck);
}
