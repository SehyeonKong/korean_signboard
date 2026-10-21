import 'package:flutter/material.dart';

/// 디자인 E 글꼴(설계서 7.7).
abstract final class GFonts {
  static const body = 'IBMPlexSansKR';
  static const mono = 'IBMPlexMono';
  static const hand = 'NanumPen';

  /// 한국어 학습 텍스트: 항상 ko 로케일로 그려 한자 글리프가 섞이지 않게 한다(설계서 9장).
  static const ko = Locale('ko');

  /// 대문자 모노 라벨(.mono).
  static TextStyle label(Color color, {double size = 10}) => TextStyle(
        fontFamily: mono,
        fontSize: size,
        fontWeight: FontWeight.w700,
        letterSpacing: size * 0.14,
        color: color,
        height: 1.2,
      );

  static TextStyle korean({required double size, FontWeight weight = FontWeight.w700, Color? color}) =>
      TextStyle(fontFamily: body, fontSize: size, fontWeight: weight, color: color, locale: ko, height: 1.15);
}
