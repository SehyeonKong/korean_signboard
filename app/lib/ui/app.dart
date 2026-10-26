import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import 'common/locales.dart';
import 'common/theme.dart';
import 'providers.dart';
import 'router.dart';

class GanpanApp extends ConsumerStatefulWidget {
  const GanpanApp({super.key});

  @override
  ConsumerState<GanpanApp> createState() => _GanpanAppState();
}

class _GanpanAppState extends ConsumerState<GanpanApp> {
  final GoRouter _router = buildRouter();

  @override
  void initState() {
    super.initState();
    // 콘텐츠 팩 준비·하루 1회 동기화(설계서 6.5). 화면은 내장 팩으로 먼저 뜨고, 바뀌면 packVersionProvider로 다시 읽는다.
    Future.microtask(() async {
      // 첫 실행이면 안내부터(FR-ONBOARD-01, AC-50)
      if (ref.read(onboardingEnabledProvider) && (await ref.read(studyRepositoryProvider).profile()).onboardedAt == null) {
        _router.go('/onboarding');
      }
      await ref.read(pruneMissingPhotosProvider)();
      await ref.read(enforceBackupBudgetProvider)();
      await ref.read(packStartupProvider)();
    });
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      locale: switch (ref.watch(settingsProvider).value?.uiLanguage) {
        'zh-Hans' => const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
        'en' => const Locale('en'),
        _ => null,
      },
      supportedLocales: SupportedLocales.all,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
