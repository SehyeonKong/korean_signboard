import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';

/// 지우기를 되돌릴 수 있게 잠시 숨겨 둔 것(미등록 간판 id·사용자 사진 id). QA L1.
final pendingDeletesProvider = NotifierProvider<PendingDeletes, Set<String>>(PendingDeletes.new);

class PendingDeletes extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void hide(String id) => state = {...state, id};

  void show(String id) => state = {...state}..remove(id);
}

/// [id]를 바로 숨기고 "Deleted · Undo" 알림을 띄운다. 알림이 Undo 없이 닫히면 [delete]로 실제로 지운다.
/// 직접 찍은 사진처럼 되살릴 수 없는 것을 실수로 지우지 않게.
void deleteWithUndo(BuildContext context, String id, Future<void> Function() delete, {VoidCallback? onDone}) {
  final container = ProviderScope.containerOf(context);
  final l = AppLocalizations.of(context);
  container.read(pendingDeletesProvider.notifier).hide(id);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(l.deleted),
      duration: const Duration(seconds: 4),
      persist: false, // 액션이 있어도 4초 뒤 닫혀야 실제로 지운다
      action: SnackBarAction(label: l.undo, onPressed: () {}),
    )).closed.then((reason) async {
      if (reason != SnackBarClosedReason.action) await delete();
      container.read(pendingDeletesProvider.notifier).show(id);
      onDone?.call();
    });
}
