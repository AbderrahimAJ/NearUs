import 'dart:math' as math;

import 'package:flutter/material.dart';

/// NearUs' intertwined blue-and-coral mark.
class NearUsMark extends StatelessWidget {
  const NearUsMark({super.key, this.width = 112, this.phase = 0});

  final double width;
  final double phase;

  static const double aspect = 1.08;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'NearUs logo: two connected shapes',
      image: true,
      child: CustomPaint(
        size: Size(width, width / aspect),
        painter: _NearUsMarkPainter(phase: phase),
      ),
    );
  }
}

class _NearUsMarkPainter extends CustomPainter {
  const _NearUsMarkPainter({required this.phase});

  final double phase;

  Offset _point(Rect rect, double x, double y) {
    return Offset(rect.left + x * rect.width, rect.top + y * rect.height);
  }

  Path _bluePath(Rect rect) {
    final p = (double x, double y) => _point(rect, x, y);
    return Path()
      ..moveTo(p(.49, .88).dx, p(.49, .88).dy)
      ..cubicTo(
        p(.27, .72).dx,
        p(.27, .72).dy,
        p(.12, .51).dx,
        p(.12, .51).dy,
        p(.18, .29).dx,
        p(.18, .29).dy,
      )
      ..cubicTo(
        p(.24, .08).dx,
        p(.24, .08).dy,
        p(.48, .06).dx,
        p(.48, .06).dy,
        p(.57, .23).dx,
        p(.57, .23).dy,
      )
      ..cubicTo(
        p(.67, .42).dx,
        p(.67, .42).dy,
        p(.55, .55).dx,
        p(.55, .55).dy,
        p(.49, .61).dx,
        p(.49, .61).dy,
      );
  }

  Path _coralPath(Rect rect) {
    final p = (double x, double y) => _point(rect, x, y);
    return Path()
      ..moveTo(p(.51, .88).dx, p(.51, .88).dy)
      ..cubicTo(
        p(.73, .72).dx,
        p(.73, .72).dy,
        p(.88, .51).dx,
        p(.88, .51).dy,
        p(.82, .29).dx,
        p(.82, .29).dy,
      )
      ..cubicTo(
        p(.76, .08).dx,
        p(.76, .08).dy,
        p(.52, .06).dx,
        p(.52, .06).dy,
        p(.43, .23).dx,
        p(.43, .23).dy,
      )
      ..cubicTo(
        p(.33, .42).dx,
        p(.33, .42).dy,
        p(.45, .55).dx,
        p(.45, .55).dy,
        p(.51, .61).dx,
        p(.51, .61).dy,
      );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      size.width * .06,
      size.height * .04,
      size.width * .88,
      size.height * .9,
    );
    final blue = _bluePath(rect);
    final coral = _coralPath(rect);
    final stroke = size.width * .105;

    void drawLoop(Path path, Color glow, Color start, Color end) {
      canvas.drawPath(
        path,
        Paint()
          ..color = glow.withValues(alpha: .22)
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke * 1.55
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      );
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [start, end],
          ).createShader(rect)
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    drawLoop(
      blue,
      const Color(0xFF16C8FF),
      const Color(0xFF19C7FF),
      const Color(0xFF073BBA),
    );
    drawLoop(
      coral,
      const Color(0xFFFF7B68),
      const Color(0xFFFF7D72),
      const Color(0xFFE51E4D),
    );

    void drawShimmer(Path path, Color color, double offset) {
      final metric = path.computeMetrics().first;
      final t = (phase + offset) % 1;
      final tangent = metric.getTangentForOffset(metric.length * t);
      if (tangent == null) return;
      final point = tangent.position;
      canvas.drawCircle(
        point,
        stroke * .48,
        Paint()
          ..color = color.withValues(alpha: .22)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
      canvas.drawCircle(
        point,
        stroke * .19,
        Paint()..color = Colors.white.withValues(alpha: .9),
      );
    }

    drawShimmer(blue, const Color(0xFF39D8FF), 0);
    drawShimmer(coral, const Color(0xFFFFB0A3), .5);

    final center = Offset(size.width * .5, size.height * .57);
    canvas.drawCircle(
      center,
      stroke * (.10 + .035 * math.sin(phase * math.pi * 2)),
      Paint()..color = Colors.white.withValues(alpha: .75),
    );
  }

  @override
  bool shouldRepaint(_NearUsMarkPainter oldDelegate) =>
      oldDelegate.phase != phase;
}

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
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.of(context).disableAnimations;
    if (widget.animate && !_reduceMotion) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
      _controller.value = 0;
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
    final accent =
        theme.brightness == Brightness.dark
            ? const Color(0xFFFF766F)
            : const Color(0xFFE94F63);
    return AnimatedBuilder(
      animation: _controller,
      builder:
          (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NearUsMark(
                width: widget.markWidth,
                phase: _reduceMotion ? 0 : _controller.value,
              ),
              SizedBox(height: widget.markWidth * .12),
              Text.rich(
                TextSpan(
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontSize: widget.markWidth * .34,
                  ),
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
            ],
          ),
    );
  }
}
