import 'package:flutter/widgets.dart';

/// 스크롤 뷰 아래에 내용이 더 있으면 아래 가장자리를 [color]로 흐리게 해서 스크롤할 수 있음을 알린다(QA M6·M7).
class MoreBelowFade extends StatefulWidget {
  const MoreBelowFade({super.key, required this.color, required this.child});

  final Color color;

  /// 세로 스크롤 뷰.
  final Widget child;

  @override
  State<MoreBelowFade> createState() => _MoreBelowFadeState();
}

class _MoreBelowFadeState extends State<MoreBelowFade> {
  var _more = false;

  bool _update(ScrollMetrics m) {
    if (m.axis != Axis.vertical) return false;
    final more = m.extentAfter > 1;
    if (more != _more) setState(() => _more = more);
    return false;
  }

  @override
  Widget build(BuildContext context) => NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => _update(n.metrics),
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) => _update(n.metrics),
          child: Stack(children: [
            widget.child,
            if (_more)
              Positioned(
                key: const ValueKey('more-below'),
                left: 0,
                right: 0,
                bottom: 0,
                height: 36,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [widget.color.withValues(alpha: 0), widget.color],
                      ),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      );
}
