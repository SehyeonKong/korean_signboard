import 'package:flutter/material.dart';

import 'tokens.dart';

/// 프로토타입 .chip: 고르면 강조(라이트 navy, 다크 accent).
class GChip extends StatelessWidget {
  const GChip({super.key, required this.label, required this.selected, required this.onTap, this.dot});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// 카테고리 색 점.
  final Color? dot;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = selected ? (dark ? t.accent : t.ink) : t.paper;
    final fg = selected ? Colors.white : t.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: bg,
        shape: StadiumBorder(side: BorderSide(color: selected ? bg : t.line, width: 1.5)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (dot != null) ...[
                Container(width: 9, height: 9, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
                const SizedBox(width: 6),
              ],
              Flexible(child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: fg))),
            ]),
          ),
        ),
      ),
    );
  }
}
