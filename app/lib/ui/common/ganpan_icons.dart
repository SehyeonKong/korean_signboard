import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// 프로토타입(디자인 E)의 선 아이콘. stroke·fill의 currentColor는 [GIcon.color]로 칠한다.
abstract final class GIcons {
  static const learn =
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"><rect x="4.5" y="5" width="11" height="15" rx="2.5" transform="rotate(-8 10 12)"/><rect x="9" y="4" width="11" height="16" rx="2.5"/></svg>';
  static const book =
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 6.5C10 5 7 4.5 4 5v13c3-.5 6 0 8 1.5 2-1.5 5-2 8-1.5V5c-3-.5-6 0-8 1.5zM12 6.5v13"/></svg>';
  static const camera =
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"><path d="M4 8.5A2.5 2.5 0 0 1 6.5 6H8l1.5-2h5L16 6h1.5A2.5 2.5 0 0 1 20 8.5v9a2.5 2.5 0 0 1-2.5 2.5h-11A2.5 2.5 0 0 1 4 17.5z"/><circle cx="12" cy="12.5" r="3.5"/></svg>';
  static const deck =
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"><rect x="4" y="4" width="7" height="7" rx="1.5"/><rect x="13" y="4" width="7" height="7" rx="1.5"/><rect x="4" y="13" width="7" height="7" rx="1.5"/><rect x="13" y="13" width="7" height="7" rx="1.5"/></svg>';
  static const settings =
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M4 7h10M18 7h2M4 17h4M12 17h8"/><circle cx="16" cy="7" r="2"/><circle cx="10" cy="17" r="2"/></svg>';
  static const star =
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"><path d="M12 3.2l2.7 5.5 6 .9-4.35 4.2 1 6L12 17l-5.35 2.8 1-6L3.3 9.6l6-.9z"/></svg>';
  static const starFilled =
      '<svg viewBox="0 0 24 24" fill="currentColor" stroke="currentColor" stroke-width="2" stroke-linejoin="round"><path d="M12 3.2l2.7 5.5 6 .9-4.35 4.2 1 6L12 17l-5.35 2.8 1-6L3.3 9.6l6-.9z"/></svg>';
  static const undo =
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M9 5 4 10l5 5"/><path d="M4 10h10a5.5 5.5 0 0 1 0 11h-2"/></svg>';
  static const speaker =
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M11 5L6 9H3v6h3l5 4V5z"/><path d="M15.5 8.5a5 5 0 0 1 0 7"/><path d="M18.5 5.5a9 9 0 0 1 0 13"/></svg>';
  static const plane =
      '<svg viewBox="0 0 24 24"><path fill="currentColor" d="M21 16v-2l-8-5V3.5a1.5 1.5 0 0 0-3 0V9l-8 5v2l8-2.5V19l-2 1.5V22l3.5-1 3.5 1v-1.5L13 19v-5.5z"/></svg>';
  static const check =
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.8" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12.5l4.5 4.5L19 7.5"/></svg>';
  static const flag =
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M5 21V4M5 4h11l-2 4 2 4H5"/></svg>';
  static const help =
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><path d="M9.5 9.5a2.5 2.5 0 1 1 3.5 2.3c-.6.3-1 .9-1 1.6v.6"/><circle cx="12" cy="17" r=".6" fill="currentColor"/></svg>';
  static const play = '<svg viewBox="0 0 24 24" fill="currentColor"><path d="M7 5v14l11.5-7z"/></svg>';
  static const flip =
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 12a8 8 0 0 1 14-5.3M20 12a8 8 0 0 1-14 5.3"/><path d="M18 3v4h-4M6 21v-4h4"/></svg>';

  /// 우표 속 카테고리 그림(흰색). 팩에 새 카테고리가 생기면 [categoryFallback]을 쓴다.
  static const category = <String, String>{
    'transit':
        '<path d="M27 21v-2l-8-5V8.5a1.5 1.5 0 0 0-3 0V14l-8 5v2l8-2.5V24l-2 1.5V27l3.5-1 3.5 1v-1.5L19 24v-5.5z" fill="#fff" transform="rotate(90 17.5 17)"/>',
    'info':
        '<circle cx="18" cy="15" r="11" fill="none" stroke="#fff" stroke-width="2.6"/><path d="M18 13v8M18 9v.01" stroke="#fff" stroke-width="3" stroke-linecap="round"/>',
    'food':
        '<path d="M6 15h24a12 9 0 0 1-24 0z" fill="#fff"/><path d="M14 3l4 10M22 3l-2 10" stroke="#fff" stroke-width="2.2" stroke-linecap="round"/>',
    'medical':
        '<g transform="rotate(-25 18 15)"><rect x="3" y="9" width="30" height="12" rx="6" fill="#fff"/><rect x="3" y="9" width="15" height="12" rx="6" fill="#FFE1D8"/><path d="M18 9v12" stroke="#E8553A" stroke-width="2"/></g>',
    'services': '<path d="M18 4l12 10v13H6V14z" fill="#fff"/><rect x="15" y="18" width="6" height="9" fill="#E8553A"/>',
    'chain':
        '<path d="M5 12l3-7h20l3 7z" fill="#fff"/><path d="M7 13h22v14H7z" fill="none" stroke="#fff" stroke-width="2.4"/><rect x="15" y="18" width="6" height="9" fill="#fff"/>',
  };
  static const categoryFallback = '<circle cx="18" cy="15" r="9" fill="#fff"/>';

  static String categorySvg(String id) =>
      '<svg viewBox="0 0 36 30">${category[id] ?? categoryFallback}</svg>';
}

class GIcon extends StatelessWidget {
  const GIcon(this.svg, {super.key, this.size = 24, this.color});

  final String svg;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? DefaultTextStyle.of(context).style.color!;
    return SvgPicture.string(svg, width: size, height: size, theme: SvgTheme(currentColor: c));
  }
}
