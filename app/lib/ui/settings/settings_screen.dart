import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ganpan_core/ganpan_core.dart';
import 'package:go_router/go_router.dart';

import '../../app_version.dart';
import '../../l10n/app_localizations.dart';
import '../common/chips.dart';
import '../common/paper.dart';
import '../common/tokens.dart';
import '../common/typography.dart';
import '../providers.dart';
import 'credits_screen.dart';

/// 설정(PRD FR-SET-01). M1: 화면 테마, 방문 경험, 자동 재생. 나머지 항목은 해당 단계에서 더한다.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value;
    final profile = ref.watch(profileProvider).value;
    if (settings == null) return const Scaffold(body: SizedBox.expand());

    Future<void> save(Settings s) => ref.read(settingsProvider.notifier).save(s);
    Future<void> setVisit(VisitExperience v) async {
      final n = await ref.read(setVisitExperienceProvider)(v);
      ref.invalidate(profileProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(n > 0 ? l.visitKnown(n) : l.visitSaved)));
      }
    }

    return Scaffold(
      body: GroundBackground(
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
            Text(l.tabSettings, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: t.gInk)),
            const SizedBox(height: 12),
            _Panel(no: 1, title: l.tabSettings, children: [
              _Row(
                title: l.language,
                desc: l.languageD,
                child: Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final (code, label) in [(null, l.lang_system), ('en', 'English'), ('zh-Hans', '简体中文')])
                    GChip(
                      key: ValueKey('lang-${code ?? 'system'}'),
                      label: label,
                      selected: settings.uiLanguage == code,
                      onTap: () => save(settings.copyWith(uiLanguage: () => code)),
                    ),
                ]),
              ),
              _Row(
                title: l.theme,
                desc: l.themeD,
                child: Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final (m, label) in [
                    (AppThemeMode.light, l.th_light),
                    (AppThemeMode.dark, l.th_dark),
                    (AppThemeMode.system, l.th_system),
                  ])
                    GChip(
                      label: label,
                      selected: settings.themeMode == m,
                      onTap: () => save(settings.copyWith(themeMode: m)),
                    ),
                ]),
              ),
              _Row(
                title: l.visitQ2,
                desc: l.visitD2,
                child: Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final (v, label) in [
                    (VisitExperience.first, l.vs_first),
                    (VisitExperience.once, l.vs_once),
                    (VisitExperience.repeat, l.vs_repeat),
                  ])
                    GChip(
                      label: label,
                      selected: (profile?.effectiveVisit ?? VisitExperience.once) == v,
                      onTap: () => setVisit(v),
                    ),
                ]),
              ),
              _Row(
                title: l.autoSpeak,
                desc: l.autoSpeakD,
                trailing: Semantics(
                  label: l.autoSpeak,
                  child: Switch(
                    value: settings.autoPlay,
                    activeTrackColor: t.accent,
                    onChanged: (v) => save(settings.copyWith(autoPlay: v)),
                  ),
                ),
              ),
              _Row(
                title: l.stable,
                desc: l.stableD,
                child: Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final ms in Settings.stableChoices)
                    GChip(
                      key: ValueKey('stable-$ms'),
                      label: '${ms / 1000}s',
                      selected: settings.stableMs == ms,
                      onTap: () => save(settings.copyWith(stableMs: ms)),
                    ),
                ]),
              ),
              _Row(
                title: l.introAgain,
                desc: l.introAgainD,
                trailing: TextButton(
                  key: const ValueKey('intro-again'),
                  onPressed: () => context.push('/onboarding?replay=1'),
                  child: Text(l.show),
                ),
              ),
            ]),
            const SizedBox(height: 16),
            _Panel(no: 2, title: l.dataPanel, children: [
              _Row(
                title: l.dataSaver,
                desc: l.dataSaverD,
                trailing: Semantics(
                  label: l.dataSaver,
                  child: Switch(
                    key: const ValueKey('data-saver'),
                    value: settings.dataSaver,
                    activeTrackColor: t.accent,
                    onChanged: (v) => save(settings.copyWith(dataSaver: v)),
                  ),
                ),
              ),
              const _ModelRow(),
              _Row(
                title: l.backup,
                desc: switch (ref.watch(backupStatusProvider).value) {
                  final s? => l.backupD(s.inBackup, s.local),
                  null => '',
                },
              ),
            ]),
            const SizedBox(height: 16),
            _Panel(no: 3, title: l.aboutPanel, children: [
              if (ref.watch(privacyUrlProvider) case final url?)
                _Row(
                  title: l.privacy,
                  desc: l.privacyD,
                  trailing: TextButton(
                    onPressed: () => ref.read(urlOpenerProvider)(url),
                    child: Text(l.show),
                  ),
                ),
              _Row(
                title: l.credits,
                desc: l.creditsD,
                trailing: TextButton(
                  key: const ValueKey('open-credits'),
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CreditsScreen())),
                  child: Text(l.show),
                ),
              ),
              _Row(
                title: l.stats,
                desc: l.statsD,
                trailing: TextButton(
                  key: const ValueKey('stats-copy'),
                  onPressed: () async {
                    final json = await ref.read(exportStatsProvider)();
                    await Clipboard.setData(ClipboardData(text: const JsonEncoder.withIndent('  ').convert(json)));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.statsCopied)));
                    }
                  },
                  child: Text(l.statsCopy),
                ),
              ),
              _Row(
                title: l.ossLicenses,
                desc: 'Ganpan $kAppVersion · ${l.ossLicensesD}',
                trailing: TextButton(
                  onPressed: () => showLicensePage(context: context, applicationName: 'Ganpan', applicationVersion: kAppVersion),
                  child: Text(l.show),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}

/// 여권 페이지 패널(위에 남색 띠와 번호).
class _Panel extends StatelessWidget {
  const _Panel({required this.no, required this.title, required this.children});

  final int no;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(color: t.paper, borderRadius: BorderRadius.circular(18), boxShadow: paperShadowSm),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            height: 34,
            color: t.band,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(children: [
              Text(title.toUpperCase(), style: GFonts.label(Colors.white)),
              const Spacer(),
              Text('NO. ${no.toString().padLeft(2, '0')}', style: GFonts.label(t.gold)),
            ]),
          ),
          for (final (i, c) in children.indexed) ...[
            if (i > 0) Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: DashedLine(color: t.line)),
            c,
          ],
        ]),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.title, required this.desc, this.child, this.trailing});

  final String title;
  final String desc;
  final Widget? child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: t.ink)),
              const SizedBox(height: 2),
              Text(desc, style: TextStyle(fontSize: 12.5, color: t.inkSoft)),
            ]),
          ),
          ?trailing,
        ]),
        if (child != null) ...[const SizedBox(height: 10), child!],
      ]),
    );
  }
}

/// 번역 모델(설계서 7.6): 지금 언어 모델 상태와 받기·지우기(FR-SET-01, FR-MT-06).
class _ModelRow extends ConsumerStatefulWidget {
  const _ModelRow();

  @override
  ConsumerState<_ModelRow> createState() => _ModelRowState();
}

class _ModelRowState extends ConsumerState<_ModelRow> {
  ModelState? _state;
  String? _lang;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = Localizations.localeOf(context).languageCode == 'zh' ? 'zh' : 'en';
    if (lang != _lang) {
      _lang = lang;
      _refresh();
    }
  }

  Future<void> _refresh() async {
    final s = await ref.read(textTranslatorProvider).modelState(_lang!);
    if (mounted) setState(() => _state = s);
  }

  Future<void> _download() async {
    setState(() => _state = ModelState.downloading);
    final s = await ref.read(textTranslatorProvider).download(_lang!);
    if (mounted) setState(() => _state = s);
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(textTranslatorProvider).deleteModel(_lang!);
    await _refresh();
    messenger.showSnackBar(SnackBar(content: Text(l.modelDeleted)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = _state;
    return _Row(
      title: '${l.model} · ${_lang == 'zh' ? l.modelPairZh : l.modelPairEn}',
      desc: switch (s) {
        ModelState.ready => l.modelReady(translationModelMb),
        ModelState.downloading => l.modelBusy,
        ModelState.missing || null => l.modelMissing,
      },
      trailing: switch (s) {
        ModelState.ready => TextButton(key: const ValueKey('model-delete'), onPressed: _delete, child: Text(l.modelDelete)),
        ModelState.missing => TextButton(key: const ValueKey('model-download'), onPressed: _download, child: Text(l.modelDownload)),
        _ => null,
      },
    );
  }
}
