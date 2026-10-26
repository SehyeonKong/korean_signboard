import '../common/locale_pick.dart';
import '../dictionary/sign_entry.dart';
import '../matching/normalizer.dart';
import '../matching/sign_matcher.dart';

enum PlateSource { dictionary, machine }

/// 판을 탭하면 여는 시트.
enum PlateTap { detail, simple }

/// 트랙 하나에 그릴 것(설계서 3.5 OverlayPlanner).
sealed class PlatePlan {
  const PlatePlan();
}

/// 덮지 않는다.
final class NoPlate extends PlatePlan {
  const NoPlate();
}

final class TextPlate extends PlatePlan {
  const TextPlate({
    required this.text,
    required this.source,
    required this.tap,
    this.entry,
    this.bookmark = false,
    this.underlineCategory,
  });

  final String text;
  final PlateSource source;
  final PlateTap tap;

  /// 사전 항목(학습 간판). 없으면 기계 번역만.
  final SignEntry? entry;

  /// 오른쪽 위 📖.
  final bool bookmark;

  /// 판 아래 가장자리 카테고리 색 밑줄.
  final String? underlineCategory;
}

/// 퀴즈 모드: 학습 간판에 "?" 배지만.
final class QuizMarker extends PlatePlan {
  const QuizMarker(this.entry);

  final SignEntry entry;
}

/// 판에 쓸 내용 정하기(PRD FR-OVERLAY-04·05). 순수.
abstract final class OverlayPlanner {
  static PlatePlan plan({
    required String raw,
    required MatchResult? match,
    required String? translation,
    required bool quiz,
    required String locale,
  }) {
    final entry = match?.entry;
    if (quiz) return entry == null ? const NoPlate() : QuizMarker(entry);

    final mt = _usable(translation, raw);
    if (match == null || entry == null) {
      return mt == null ? const NoPlate() : TextPlate(text: mt, source: PlateSource.machine, tap: PlateTap.simple);
    }

    final label = pickByLocale(entry.translations, locale)?.label ?? entry.keyword;
    if (match.kind != MatchKind.partial) {
      return TextPlate(
        text: label,
        source: PlateSource.dictionary,
        tap: PlateTap.detail,
        entry: entry,
        bookmark: true,
        underlineCategory: entry.categoryId,
      );
    }
    if (mt != null) {
      return TextPlate(
        text: mt,
        source: PlateSource.machine,
        tap: PlateTap.detail,
        entry: entry,
        bookmark: true,
        underlineCategory: entry.categoryId,
      );
    }
    final (s, e) = match.span;
    final rest = (raw.substring(0, s) + raw.substring(e)).replaceAll(_edgeJunk, '').trim();
    return TextPlate(
      text: rest.isEmpty ? label : '$rest · $label',
      source: PlateSource.dictionary,
      tap: PlateTap.detail,
      entry: entry,
      bookmark: true,
    );
  }

  static final _edgeJunk = RegExp(r'^[\s\p{P}\p{S}]+|[\s\p{P}\p{S}]+$', unicode: true);

  /// 빈 번역, 원문과 같은 번역은 없는 것으로 본다(고유명사를 그대로 둔 경우).
  static String? _usable(String? mt, String raw) {
    if (mt == null || mt.trim().isEmpty) return null;
    return Normalizer.brandKey(mt) == Normalizer.brandKey(raw) ? null : mt.trim();
  }
}
