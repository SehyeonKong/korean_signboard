import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ganpan_core/ganpan_core.dart';

import '../../l10n/app_localizations.dart';
import '../common/pack_image.dart';
import '../common/paper.dart';
import '../common/tokens.dart';
import '../common/typography.dart';
import '../learn/widgets/card_faces.dart' show licenseLabel;
import '../providers.dart';

/// 사진 한 장의 출처와 그 사진을 쓰는 항목들.
final class PhotoCredit {
  const PhotoCredit(this.image, this.keywords);

  final ImageAsset image;
  final List<String> keywords;
}

/// 팩의 cc·edited 사진 전부(같은 파일은 한 번, 팩 순서). PRD FR-IMG-03, AC-24.
final photoCreditsProvider = FutureProvider.autoDispose<List<PhotoCredit>>((ref) async {
  final dict = ref.watch(dictionaryProvider);
  final byPath = <String, (ImageAsset, List<String>)>{};
  for (final e in await dict.all()) {
    for (final id in e.imageIds) {
      final img = await dict.image(id);
      if (img == null || (img.source != ImageSource.cc && img.source != ImageSource.edited)) continue;
      final slot = byPath.putIfAbsent(img.path, () => (img, <String>[]));
      if (!slot.$2.contains(e.keyword)) slot.$2.add(e.keyword);
    }
  }
  return [for (final (img, words) in byPath.values) PhotoCredit(img, words)];
});

/// 사진 출처 화면(설정 → Photo credits).
class CreditsScreen extends ConsumerWidget {
  const CreditsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final credits = ref.watch(photoCreditsProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l.credits), backgroundColor: t.paperAlt, foregroundColor: t.ink),
      body: GroundBackground(
        child: credits == null
            ? const SizedBox.expand()
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: credits.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Text(l.creditsIntro, style: TextStyle(fontSize: 14, height: 1.4, color: t.gInk));
                  }
                  return _CreditTile(credit: credits[i - 1]);
                },
              ),
      ),
    );
  }
}

class _CreditTile extends StatelessWidget {
  const _CreditTile({required this.credit});

  final PhotoCredit credit;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final img = credit.image;
    return DecoratedBox(
      key: ValueKey('credit-${img.id}'),
      decoration: BoxDecoration(color: t.paper, borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            decoration: const BoxDecoration(
              boxShadow: [BoxShadow(color: Color(0x4014213D), blurRadius: 6, offset: Offset(0, 2))],
            ),
            child: Image(
              image: packImage(img.path),
              width: 64,
              height: 64,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => SizedBox.square(dimension: 64, child: ColoredBox(color: t.paperAlt)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: CreditText(image: img, keywords: credit.keywords)),
        ]),
      ),
    );
  }
}

/// 저작자 표시 한 줄을 화면 언어로 조립한다(팩의 영어 attribution 대신, QA M3·M4).
String creditLine(AppLocalizations l, ImageAsset image) {
  final license = licenseLabel(image.license, l) ?? '';
  final author = image.author;
  return [
    author == null || author.isEmpty ? license : l.photoCredit(author, license),
    if (image.source == ImageSource.edited) l.editedNote,
  ].where((x) => x.isNotEmpty).join(' · ');
}

/// 저작자 표시 문구 + 원본 주소(누르면 브라우저, 길게 누르면 복사). 카드 ⓘ 시트도 같이 쓴다.
class CreditText extends StatelessWidget {
  const CreditText({super.key, required this.image, this.keywords = const []});

  final ImageAsset image;
  final List<String> keywords;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    final url = image.sourceUrl;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(creditLine(l, image), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.ink)),
      if (keywords.isNotEmpty)
        Text(l.usedFor(keywords.join(', ')), style: GFonts.korean(size: 12, weight: FontWeight.w400, color: t.inkSoft)),
      if (url != null) ...[
        const SizedBox(height: 4),
        GestureDetector(
          onTap: () => ProviderScope.containerOf(context).read(urlOpenerProvider)(url),
          onLongPress: () => Clipboard.setData(ClipboardData(text: url)),
          child: Text(
            Uri.decodeFull(url),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: t.navy, decoration: TextDecoration.underline),
          ),
        ),
      ],
    ]);
  }
}

/// 카드 사진 ⓘ: 그 사진의 저작자 표시(FR-IMG-03).
Future<void> showPhotoInfo(BuildContext context, ImageAsset image) => showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.tokens.paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (context) => SafeArea(
        child: Padding(
          key: const ValueKey('photo-info-sheet'),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(AppLocalizations.of(context).photoInfo.toUpperCase(), style: GFonts.label(context.tokens.inkSoft, size: 11)),
            const SizedBox(height: 10),
            CreditText(image: image),
          ]),
        ),
      ),
    );
