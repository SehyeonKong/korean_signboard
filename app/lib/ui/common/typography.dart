import 'package:flutter/material.dart';

/// 디자인 E 글꼴(설계서 7.7).
abstract final class GFonts {
  static const body = 'GanpanSansKR'; // IBM Plex Sans KR 부분집합(tool/subset_fonts.py)
  static const mono = 'IBMPlexMono';
  static const hand = 'NanumPen';

  /// 모노 라벨의 대체 글꼴(한글 등). 골든 테스트는 CJK 테스트 글꼴을 덧붙인다.
  static List<String> labelFallback = const [body];

  /// 한국어 학습 텍스트: 항상 ko 로케일로 그려 한자 글리프가 섞이지 않게 한다(설계서 9장).
  static const ko = Locale('ko');

  /// 대문자 모노 라벨(.mono).
  static TextStyle label(Color color, {double size = 10}) => TextStyle(
        fontFamily: mono,
        fontFamilyFallback: labelFallback, // 모노 글꼴에 없는 한글(사증 등)은 Plex KR로
        fontSize: size,
        fontWeight: FontWeight.w700,
        letterSpacing: size * 0.14,
        color: color,
        height: 1.2,
      );

  static TextStyle korean({required double size, FontWeight weight = FontWeight.w700, Color? color}) =>
      TextStyle(fontFamily: body, fontSize: size, fontWeight: weight, color: color, locale: ko, height: 1.15);
}
