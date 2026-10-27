import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import 'camera/camera_screen.dart';
import 'common/ganpan_icons.dart';
import 'deck/deck_screen.dart';
import 'learn/learn_screen.dart';
import 'onboarding/onboarding_screen.dart';
import 'settings/settings_screen.dart';

/// 하단 4탭 셸(설계서 7.1). 탭마다 내비게이션 스택을 따로 둔다.
GoRouter buildRouter() => GoRouter(
      initialLocation: '/learn',
      routes: [
        // 첫 실행 안내(설계서 7.6). ?replay=1 = 설정의 Show intro again(질문 없음)
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => OnboardingScreen(replay: state.uri.queryParameters['replay'] == '1'),
        ),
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
    // 다른 탭에서 뒤로가기 → 앱을 닫지 않고 첫 탭(학습)으로(안드로이드 관례, QA L10)
    return PopScope(
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(0);
      },
      child: Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          for (final (icon, label) in [
            (GIcons.learn, l.tabLearn),
            (GIcons.camera, l.tabCamera),
            (GIcons.deck, l.tabDeck),
            (GIcons.settings, l.tabSettings),
          ])
            NavigationDestination(icon: GIcon(icon, size: 22), label: label.toUpperCase()),
        ],
      ),
      ),
    );
  }
}
