import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../l10n/app_localizations.dart';
import '../common/chips.dart';
import '../common/tokens.dart';
import '../common/typography.dart';
import '../providers.dart';
import 'learn_controller.dart';

/// 학습 범위 시트(PRD FR-SRS-08): 전체·여행 필수·★·My Street + 카테고리별(팩 순서).
/// 적용하면 설정에 저장하고 회차를 다시 만든다.
Future<void> showScopeSheet(BuildContext context, WidgetRef ref) async {
  final settings = await ref.read(settingsProvider.future);
  final catalog = await ref.read(categoriesProvider.future);
  if (!context.mounted) return;
  final chosen = await showModalBottomSheet<StudyScope>(
    context: context,
    backgroundColor: context.tokens.paper,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
    builder: (context) => _ScopeSheet(initial: settings.studyScope, catalog: catalog),
  );
  if (chosen == null || chosen == settings.studyScope) return;
  await ref.read(settingsProvider.notifier).save(settings.copyWith(studyScope: chosen));
  await ref.read(learnControllerProvider.notifier).restart();
}

/// 학습 범위 이름(시트 칩·노선도 안내).
String scopeLabel(AppLocalizations l, StudyScope s, CategoryCatalog catalog, String tag) => switch (s) {
      ScopeAll() => l.scopeAll,
      ScopeEssentials() => l.scopeEssentials,
      ScopeFavorites() => l.scopeFavs,
      ScopeMyStreet() => l.scopeStreet,
      ScopeCategory(:final categoryId) => catalog.byId(categoryId)?.nameFor(tag) ?? l.scopeAll,
    };

class _ScopeSheet extends ConsumerStatefulWidget {
  const _ScopeSheet({required this.initial, required this.catalog});

  final StudyScope initial;
  final CategoryCatalog catalog;

  @override
  ConsumerState<_ScopeSheet> createState() => _ScopeSheetState();
}

class _ScopeSheetState extends ConsumerState<_ScopeSheet> {
  late StudyScope _scope = widget.initial;

  /// 고른 범위로 지금 회차를 만들 수 있는지(null = 확인 중). 비었으면 Apply 전에 알린다(QA H2).
  bool? _hasCards = true;

  Future<void> _pick(StudyScope s) async {
    setState(() {
      _scope = s;
      _hasCards = null;
    });
    final ok = (await planFor(ref.read, s)).isNotEmpty;
    if (mounted && _scope == s) setState(() => _hasCards = ok);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final tag = Localizations.localeOf(context).toLanguageTag();
    final dark = Theme.of(context).brightness == Brightness.dark;
    Widget chip(StudyScope s, String label, {Rgb? dot}) => GChip(
          label: label,
          selected: _scope == s,
          dot: dot == null ? null : Color.fromARGB(255, dot.r, dot.g, dot.b),
          onTap: () => _pick(s),
        );
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.filter, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: t.ink)),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            chip(const ScopeAll(), l.scopeAll),
            chip(const ScopeEssentials(), l.scopeEssentials),
            chip(const ScopeFavorites(), l.scopeFavs),
            chip(const ScopeMyStreet(), l.scopeStreet),
          ]),
          const SizedBox(height: 16),
          Text(l.byCategory.toUpperCase(), style: GFonts.label(t.inkSoft)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in widget.catalog.ordered) chip(ScopeCategory(c.id), c.nameFor(tag), dot: dark ? c.dark : c.light),
          ]),
          const SizedBox(height: 20),
          if (_hasCards == false) ...[
            Text(l.scopeEmptyHint, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: t.inkSoft)),
            const SizedBox(height: 10),
          ],
          FilledButton(
            onPressed: _hasCards == true ? () => Navigator.of(context).pop(_scope) : null,
            style: FilledButton.styleFrom(
              backgroundColor: dark ? Colors.white : t.ink,
              foregroundColor: dark ? const Color(0xFF14213D) : Colors.white,
              disabledBackgroundColor: t.line,
              disabledForegroundColor: t.inkSoft,
              minimumSize: const Size.fromHeight(52),
              shape: const StadiumBorder(),
            ),
            child: Text(l.apply, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ),
        ]),
        ),
      ),
    );
  }
}
