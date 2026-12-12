import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lingoshelf/config/shared_preference_provider.dart';

/// A fixed, low-contrast print on the home canvas. It stays behind scrolling
/// content, outside the reader route, and never repaints on a page scroll.
class ShelfBackdrop extends StatelessWidget {
  const ShelfBackdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final plain = Prefs().eInkMode ||
        (dark && Prefs().trueDarkMode) ||
        MediaQuery.highContrastOf(context);
    return ColoredBox(
        color: theme.scaffoldBackgroundColor,
        child: Stack(fit: StackFit.expand, children: [
          if (!plain)
            IgnorePointer(
                child: RepaintBoundary(
                    child: CustomPaint(
                        painter:
                            _ContourPrint(theme.colorScheme.primary, dark)))),
          child,
        ]));
  }
}

class _ContourPrint extends CustomPainter {
  const _ContourPrint(this.ink, this.dark);
  final Color ink;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width, h = size.height;
    final span = math.min(w, math.min(h * 1.15, 540.0));
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .85;
    final clear = ink.withValues(alpha: 0);
    final pigment = ink.withValues(alpha: dark ? .158 : .142);
    void wash(Offset center, double radius) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      canvas.drawRect(
          rect,
          Paint()
            ..shader = RadialGradient(
                    colors: [ink.withValues(alpha: dark ? .095 : .088), clear])
                .createShader(rect));
    }

    void star(Offset pt, double r) {
      final shape = Path()..moveTo(0, -r * 1.35);
      for (int i = 0; i < 4; i++) {
        final x = [r, 0.0, -r, 0.0][i];
        final y = [0.0, r * 1.35, 0.0, -r * 1.35][i];
        shape.quadraticBezierTo(0, 0, x, y);
      }
      canvas.drawPath(shape.shift(pt),
          Paint()..color = ink.withValues(alpha: dark ? .32 : .28));
    }

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    wash(Offset(w, span * .06), span * .61);
    wash(Offset(0, h * .78), span * .64);
    // Striations of a hill entering from the top right.
    line.shader = LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [pigment, ink.withValues(alpha: .092), clear],
            stops: const [0, .52, 1])
        .createShader(Rect.fromLTWH(w - span * .76, 0, span * .76, span * .4));
    for (int i = 0; i < 22; i++) {
      final t = i / 21;
      canvas.drawPath(
          Path()
            ..moveTo(w - span * (.68 - .44 * t), -1)
            ..cubicTo(
                w - span * (.38 - .23 * t),
                span * (.32 - .17 * t),
                w - span * (.32 - .25 * t),
                span * (.04 - .12 * t),
                w + 2,
                span * (.43 - .35 * t)),
          line);
    }
    star(Offset(w - span * .381, span * .083), 4.2);
    star(Offset(w - span * .327, span * .058), 2.0);

    // A second set of lines suggests the open pages of a book.
    line.shader = LinearGradient(
            colors: [pigment, ink.withValues(alpha: .038), clear],
            stops: const [0, .54, 1])
        .createShader(Rect.fromLTWH(0, h - span, span, span));
    for (int i = 0; i < 23; i++) {
      final t = i / 22;
      canvas.drawPath(
          Path()
            ..moveTo(-2, h - span * (.71 - .4 * t))
            ..cubicTo(
                span * (.36 - .21 * t),
                h - span * (.69 - .43 * t),
                span * (.21 + .21 * t),
                h - span * (.15 + .09 * t),
                span * 1.04,
                h - span * (.39 - .37 * t)),
          line);
    }
    line.shader = LinearGradient(
            colors: [clear, ink.withValues(alpha: .085), pigment],
            stops: const [0, .72, 1])
        .createShader(
            Rect.fromLTWH(w - span * .8, h - span * .8, span * .8, span * .8));
    for (int i = 0; i < 17; i++) {
      final t = i / 16;
      canvas.drawPath(
          Path()
            ..moveTo(w - span * .82, h + 1)
            ..cubicTo(
                w - span * .51,
                h - span * (.53 - .36 * t),
                w - span * .21,
                h - span * (.25 - .28 * t),
                w + 1,
                h - span * (.63 - .35 * t)),
          line);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ContourPrint old) => old.ink != ink || old.dark != dark;
}
