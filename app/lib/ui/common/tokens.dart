import 'package:flutter/material.dart';
import 'package:ganpan_core/ganpan_core.dart';

/// 디자인 E '간판 여권' 토큰(설계서 7.7, 프로토타입 CSS 변수). 카테고리 색은 팩 데이터라 여기 두지 않는다.
@immutable
class GanpanTokens extends ThemeExtension<GanpanTokens> {
  const GanpanTokens({
    required this.ground,
    required this.groundStops,
    required this.groundLines,
    required this.gInk,
    required this.gMuted,
    required this.gLine,
    required this.skyInk,
    required this.skyOpacity,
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
    required this.tag,
    required this.tagInk,
    required this.bar,
    required this.barInk,
    required this.sel,
    required this.selInk,
    required this.selLabel,
    required this.cta,
    required this.ctaInk,
    required this.againBg,
    required this.undoBg,
    required this.lockedBg,
    required this.nowRing,
    required this.playBg,
    required this.playInk,
    required this.band,
  });

  /// 바깥 배경(그라운드) 세로 그라데이션: 라이트 G6, 다크 G2.
  final List<Color> ground;
  final List<double> groundStops;

  /// 배경의 여권 무늬 고리 색.
  final Color groundLines;

  /// 배경 위 글자·선.
  final Color gInk;
  final Color gMuted;
  final Color gLine;
  final Color skyInk;
  final double skyOpacity;

  /// 종이(카드·티켓·시트·패널): 라이트 흰 종이, 다크 D1 밤 종이.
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
  final Color tag;
  final Color tagInk;
  final Color bar;
  final Color barInk;
  final Color sel;
  final Color selInk;
  final Color selLabel;
  final Color cta;
  final Color ctaInk;
  final Color againBg;
  final Color undoBg;
  final Color lockedBg;
  final Color nowRing;
  final Color playBg;
  final Color playInk;

  /// 비자 띠.
  final Color band;

  static const light = GanpanTokens(
    ground: [Color(0xFFA9CFF2), Color(0xFFDCEBF8), Color(0xFFFCE6D4)],
    groundStops: [0, .55, 1],
    groundLines: Color(0x4DFFFFFF),
    gInk: Color(0xFF13284B),
    gMuted: Color(0xFF46607F),
    gLine: Color(0xFF8FAACB),
    skyInk: Color(0xFF13284B),
    skyOpacity: .16,
    paper: Color(0xFFFFFFFF),
    paperAlt: Color(0xFFEEF3F9),
    ink: Color(0xFF14213D),
    inkSoft: Color(0xFF5D6B85),
    line: Color(0xFFD5DEEA),
    navy: Color(0xFF14213D),
    accent: Color(0xFFE8553A),
    air: Color(0xFF2A62C9),
    good: Color(0xFF0E9F6E),
    fav: Color(0xFFE9A100),
    gold: Color(0xFFF2C14E),
    tag: Color(0xFFFFF4D6),
    tagInk: Color(0xFF5A4300),
    bar: Color(0xFFFFFFFF),
    barInk: Color(0xFF5D6B85),
    sel: Color(0xFF13284B),
    selInk: Color(0xFFFFFFFF),
    selLabel: Color(0xFF13284B),
    cta: Color(0xFF13284B),
    ctaInk: Color(0xFFFFFFFF),
    againBg: Color(0xFFFFFFFF),
    undoBg: Color(0xFFFFFFFF),
    lockedBg: Color(0x8CFFFFFF),
    nowRing: Color(0xFF14213D),
    playBg: Color(0xFF14213D),
    playInk: Color(0xFFFFFFFF),
    band: Color(0xFF14213D),
  );

  static const dark = GanpanTokens(
    ground: [Color(0xFF141B3A), Color(0xFF2E2550), Color(0xFF6B3A6E), Color(0xFFC8576B), Color(0xFFF39A6B)],
    groundStops: [0, .40, .62, .82, 1],
    groundLines: Color(0x09FFFFFF),
    gInk: Color(0xFFF6F0FA),
    gMuted: Color(0xFFB9A9CF),
    gLine: Color(0xFF5A4A7A),
    skyInk: Color(0xFF120F2A),
    skyOpacity: .62,
    paper: Color(0xFF1F2748),
    paperAlt: Color(0xFF29325A),
    ink: Color(0xFFF1F3FA),
    inkSoft: Color(0xFFA9B2CE),
    line: Color(0xFF3D4874),
    navy: Color(0xFFFFFFFF),
    accent: Color(0xFFE8553A),
    air: Color(0xFF8FB0FF),
    good: Color(0xFF0E9F6E),
    fav: Color(0xFFE9A100),
    gold: Color(0xFFF2C14E),
    tag: Color(0xFFFFF4D6),
    tagInk: Color(0xFF5A4300),
    bar: Color(0xFF141B3A),
    barInk: Color(0xFF9E95BB),
    sel: Color(0xFFE8553A),
    selInk: Color(0xFFFFFFFF),
    selLabel: Color(0xFFF6F0FA),
    cta: Color(0xFF141B3A),
    ctaInk: Color(0xFFFFFFFF),
    againBg: Color(0x8C141028),
    undoBg: Color(0x8C141028),
    lockedBg: Color(0x12FFFFFF),
    nowRing: Color(0xFFE8553A),
    playBg: Color(0xFFFFFFFF),
    playInk: Color(0xFF14213D),
    band: Color(0x47000000),
  );

  @override
  GanpanTokens copyWith() => this;

  @override
  GanpanTokens lerp(GanpanTokens? other, double t) => t < 0.5 ? this : (other ?? this);
}

extension GanpanTokensX on BuildContext {
  GanpanTokens get tokens => Theme.of(this).extension<GanpanTokens>()!;

  /// 팩 카테고리 색(라이트·다크 따로, 설계서 7.7).
  Color categoryColor(Category c) {
    final rgb = Theme.of(this).brightness == Brightness.dark ? c.dark : c.light;
    return Color.fromARGB(255, rgb.r, rgb.g, rgb.b);
  }
}
