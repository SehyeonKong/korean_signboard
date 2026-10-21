import 'package:flutter/material.dart';

/// 디자인 E '간판 여권' 토큰(설계서 7.7). 카테고리 색은 팩 데이터라 여기 두지 않는다.
@immutable
class GanpanTokens extends ThemeExtension<GanpanTokens> {
  const GanpanTokens({
    required this.ground,
    required this.paper,
    required this.paperAlt,
    required this.ink,
    required this.inkSoft,
    required this.line,
    required this.navy,
    required this.accent,
    required this.air,
    required this.good,
    required this.fav,
    required this.gold,
  });

  /// 배경 세로 그라데이션(라이트 G6, 다크 G2).
  final List<Color> ground;
  final Color paper;
  final Color paperAlt;
  final Color ink;
  final Color inkSoft;
  final Color line;
  final Color navy;
  final Color accent;
  final Color air;
  final Color good;
  final Color fav;
  final Color gold;

  static const light = GanpanTokens(
    ground: [Color(0xFFA9CFF2), Color(0xFFDCEBF8), Color(0xFFFCE6D4)],
    paper: Color(0xFFFFFFFF),
    paperAlt: Color(0xFFF4F7FB),
    ink: Color(0xFF14213D),
    inkSoft: Color(0xFF5D6B85),
    line: Color(0xFFD5DEEA),
    navy: Color(0xFF14213D),
    accent: Color(0xFFE8553A),
    air: Color(0xFF2A62C9),
    good: Color(0xFF0E9F6E),
    fav: Color(0xFFE9A100),
    gold: Color(0xFFF2C14E),
  );

  static const dark = GanpanTokens(
    ground: [
      Color(0xFF141B3A),
      Color(0xFF2E2550),
      Color(0xFF6B3A6E),
      Color(0xFFC8576B),
      Color(0xFFF39A6B),
    ],
    paper: Color(0xFF1F2748),
    paperAlt: Color(0xFF29325A),
    ink: Color(0xFFF1F3FA),
    inkSoft: Color(0xFFA9B2CE),
    line: Color(0xFF3D4874),
    // 다크의 주 버튼은 흰 바탕 + navy 글자
    navy: Color(0xFFFFFFFF),
    accent: Color(0xFFE8553A),
    air: Color(0xFF8FB0FF),
    good: Color(0xFF0E9F6E),
    fav: Color(0xFFE9A100),
    gold: Color(0xFFF2C14E),
  );

  @override
  GanpanTokens copyWith() => this;

  @override
  GanpanTokens lerp(GanpanTokens? other, double t) => t < 0.5 ? this : (other ?? this);
}

extension GanpanTokensX on BuildContext {
  GanpanTokens get tokens => Theme.of(this).extension<GanpanTokens>()!;
}
