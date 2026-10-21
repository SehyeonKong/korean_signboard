import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import 'camera/camera_screen.dart';
import 'deck/deck_screen.dart';
import 'learn/learn_screen.dart';
import 'settings/settings_screen.dart';

/// 하단 4탭 셸(설계서 7.1). 탭마다 내비게이션 스택을 따로 둔다.
GoRouter buildRouter() => GoRouter(
      initialLocation: '/learn',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => _TabShell(shell: shell),
          branches: [
            _branch('/learn', const LearnScreen()),
            _branch('/camera', const CameraScreen()),
            _branch('/deck', const DeckScreen()),
            _branch('/settings', const SettingsScreen()),
          ],
        ),
      ],
    );

StatefulShellBranch _branch(String path, Widget screen) => StatefulShellBranch(
      routes: [GoRoute(path: path, builder: (context, state) => screen)],
    );

class _TabShell extends StatelessWidget {
  const _TabShell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.style_outlined), label: l.tabLearn),
          NavigationDestination(icon: const Icon(Icons.photo_camera_outlined), label: l.tabCamera),
          NavigationDestination(icon: const Icon(Icons.collections_bookmark_outlined), label: l.tabDeck),
          NavigationDestination(icon: const Icon(Icons.settings_outlined), label: l.tabSettings),
        ],
      ),
    );
  }
}
