import 'package:flutter/material.dart';

import '../theme/brand.dart';

/// The NearUs mark: two people (coral and teal) joined by an arc.
///
/// Geometry matches tool/generate_icons.py so the in-app logo and the
/// launcher icon are the same drawing.
class NearUsMark extends StatelessWidget {
  const NearUsMark({
    super.key,
    this.width = 96,
    this.arcProgress = 1,
    this.dotScale = 1,
  });

  /// Width in logical pixels. Height follows the mark's aspect ratio.
  final double width;

  /// 0 to 1: how much of the connecting arc is drawn.
  final double arcProgress;

  /// 0 to 1 (may overshoot slightly): size of the two dots.
  final double dotScale;

  static const double aspect = 1.6;

  @override
  Widget build(BuildContext context) {
    final arcColor = Theme.of(
      context,
    ).colorScheme.onSurface.withValues(alpha: 0.42);
    return Semantics(
      label: 'NearUs logo',
      image: true,
      child: CustomPaint(
        size: Size(width, width / aspect),
        painter: _MarkPainter(
          arcProgress: arcProgress,
          dotScale: dotScale,
          arcColor: arcColor,
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({
    required this.arcProgress,
    required this.dotScale,
    required this.arcColor,
  });

  final double arcProgress;
  final double dotScale;
  final Color arcColor;

  // Unit-square geometry, cropped to this box.
  static const Offset _a = Offset(0.27, 0.58);
  static const Offset _b = Offset(0.73, 0.58);
  static const Offset _c = Offset(0.5, 0.12);
  static const double _cropLeft = 0.18;
  static const double _cropTop = 0.30;
  static const double _cropWidth = 0.64;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / _cropWidth;
    Offset p(Offset u) => Offset((u.dx - _cropLeft) * s, (u.dy - _cropTop) * s);

    final a = p(_a);
    final b = p(_b);
    final c = p(_c);

    if (arcProgress > 0) {
      final path =
          Path()
            ..moveTo(a.dx, a.dy)
            ..quadraticBezierTo(c.dx, c.dy, b.dx, b.dy);
      final metric = path.computeMetrics().first;
      final drawn = metric.extractPath(
        0,
        metric.length * arcProgress.clamp(0.0, 1.0),
      );
      canvas.drawPath(
        drawn,
        Paint()
          ..color = arcColor
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.035 * s,
      );
    }

    final radius = 0.085 * s * dotScale.clamp(0.0, 1.2);
    if (radius > 0) {
      canvas.drawCircle(a, radius, Paint()..color = Brand.coral);
      canvas.drawCircle(b, radius, Paint()..color = Brand.teal);
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.arcProgress != arcProgress ||
      old.dotScale != dotScale ||
      old.arcColor != arcColor;
}

/// Mark plus wordmark, with a short one-time draw-in animation.
/// The animation is skipped when the system asks to reduce motion.
class NearUsLogo extends StatefulWidget {
  const NearUsLogo({super.key, this.markWidth = 112, this.animate = true});

  final double markWidth;
  final bool animate;

  @override
  State<NearUsLogo> createState() => _NearUsLogoState();
}

class _NearUsLogoState extends State<NearUsLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (widget.animate && !reduceMotion) {
      _controller.forward();
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = isDark ? Brand.coral : Brand.coralDeep;
    final wordStyle = theme.textTheme.displaySmall?.copyWith(
      fontSize: widget.markWidth * 0.34,
    );

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final dots = const Interval(
          0,
          0.4,
          curve: Curves.easeOutBack,
        ).transform(t);
        final arc = const Interval(
          0.25,
          1,
          curve: Curves.easeInOutCubic,
        ).transform(t);
        final word = const Interval(
          0.45,
          1,
          curve: Curves.easeOut,
        ).transform(t);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NearUsMark(
              width: widget.markWidth,
              arcProgress: arc,
              dotScale: dots,
            ),
            SizedBox(height: widget.markWidth * 0.16),
            Opacity(
              opacity: word,
              child: Semantics(
                header: true,
                child: Text.rich(
                  TextSpan(
                    style: wordStyle,
                    children: [
                      const TextSpan(
                        text: 'Near',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      TextSpan(
                        text: 'Us',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
