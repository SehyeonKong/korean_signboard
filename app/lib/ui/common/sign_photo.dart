import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:ganpan_core/ganpan_core.dart';

import 'paper.dart';
import 'tokens.dart';

/// 간판 사진: 키워드 상자가 가운데 오도록 cover로 자르고(아주 긴 사진은 contain + 흐린 배경),
/// 키워드 위치에 점선 상자를 그린다(프로토타입 photoHTML·fitRect).
class SignPhoto extends StatefulWidget {
  const SignPhoto({super.key, required this.image, this.box, this.zoom = 1, this.showBox = true});

  final ImageProvider image;
  final NormRect? box;
  final double zoom;
  final bool showBox;

  @override
  State<SignPhoto> createState() => _SignPhotoState();
}

class _SignPhotoState extends State<SignPhoto> {
  ImageStream? _stream;
  ImageStreamListener? _listener;
  Size? _size;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(SignPhoto old) {
    super.didUpdateWidget(old);
    if (old.image != widget.image) _resolve();
  }

  void _resolve() {
    final stream = widget.image.resolve(createLocalImageConfiguration(context));
    if (stream.key == _stream?.key) return;
    _stop();
    _listener = ImageStreamListener((info, _) {
      if (mounted) setState(() => _size = Size(info.image.width.toDouble(), info.image.height.toDouble()));
    });
    _stream = stream..addListener(_listener!);
  }

  void _stop() {
    if (_listener != null) _stream?.removeListener(_listener!);
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = _size;
    return ColoredBox(
      color: const Color(0xFF151C27),
      child: size == null
          ? const SizedBox.expand()
          : LayoutBuilder(builder: (context, c) {
              final box = widget.box;
              final contain = size.width / size.height > 2.2;
              final f = fitRect(
                Size(c.maxWidth, c.maxHeight),
                size,
                contain: contain,
                focus: box == null ? const Offset(.5, .5) : Offset(box.x + box.w / 2, box.y + box.h / 2),
                zoom: widget.zoom,
              );
              const pad = 5.0;
              return Stack(clipBehavior: Clip.hardEdge, children: [
                if (contain)
                  Positioned.fill(
                    child: ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                      child: ColorFiltered(
                        colorFilter: const ColorFilter.matrix([
                          .55, 0, 0, 0, 0, //
                          0, .55, 0, 0, 0,
                          0, 0, .55, 0, 0,
                          0, 0, 0, 1, 0,
                        ]),
                        child: Image(image: widget.image, fit: BoxFit.cover),
                      ),
                    ),
                  ),
                Positioned.fromRect(rect: f, child: Image(image: widget.image, fit: BoxFit.fill)),
                if (box != null && widget.showBox)
                  Positioned(
                    left: f.left + box.x * f.width - pad,
                    top: f.top + box.y * f.height - pad,
                    width: box.w * f.width + pad * 2,
                    height: box.h * f.height + pad * 2,
                    child: CustomPaint(
                      painter: DashedRRectPainter(
                        color: context.tokens.accent,
                        halo: const Color(0xD9FFFFFF),
                      ),
                    ),
                  ),
              ]);
            }),
    );
  }
}

/// 프로토타입 fitRect: cover는 초점(fx, fy)이 가운데 오게 하되 빈 곳이 생기지 않게 자른다.
Rect fitRect(Size box, Size image, {required bool contain, required Offset focus, double zoom = 1}) {
  final s = contain
      ? math.min(box.width / image.width, box.height / image.height)
      : math.max(box.width / image.width, box.height / image.height) * zoom;
  final w = image.width * s, h = image.height * s;
  var x = (box.width - w) / 2, y = (box.height - h) / 2;
  if (!contain) {
    x = math.min(0, math.max(box.width - w, box.width / 2 - focus.dx * w));
    y = math.min(0, math.max(box.height - h, box.height / 2 - focus.dy * h));
  }
  return Rect.fromLTWH(x, y, w, h);
}
