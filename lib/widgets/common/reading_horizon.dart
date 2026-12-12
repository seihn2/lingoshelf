import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lingoshelf/config/shared_preference_provider.dart';

/// A small landscape painted at the available size. Keep the left half quiet
/// so that white type stays legible even when the title wraps.
class ReadingHorizon extends StatelessWidget {
  const ReadingHorizon({super.key, required this.child, this.radius = 24});
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final ink = Prefs().eInkMode;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: ColoredBox(
        color: ink ? Colors.black : const Color(0xff42347c),
        child: Stack(
          children: [
            if (!ink)
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(painter: _Landscape(dark, rtl)),
                ),
              ),
            child,
          ],
        ),
      ),
    );
  }
}

class _Landscape extends CustomPainter {
  const _Landscape(this.dark, this.rtl);
  final bool dark, rtl;

  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    if (s.isEmpty) return;
    c.save();
    if (rtl) {
      c.translate(w, 0);
      c.scale(-1, 1);
    }
    final area = Offset.zero & s;
    final p = Paint();
    final width = math.min(w, h * 2.6);
    final x = w - width * .197;
    final y = h * .326;
    final r = math.min(h * .137, width * .067);
    final moon = Offset(x, y);
    final sky = Rect.fromLTWH(0, 0, w, h * .69);
    c.drawRect(
      area,
      p
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [
                  Color(0xff1f1a4b),
                  Color(0xff504595),
                  Color(0xff9b81bf),
                  Color(0xffe1ac9e),
                ]
              : const [
                  Color(0xff5646b8),
                  Color(0xff8e80e5),
                  Color(0xffd29ccd),
                  Color(0xffffcfac),
                ],
          stops: const [0, .46, .8, 1],
        ).createShader(sky),
    );
    c.drawCircle(
      moon,
      3.1 * r,
      p
        ..shader = const RadialGradient(
          colors: [Color(0x77ffdeb5), Color(0x33ffe6da), Color(0x00ffdfab)],
        ).createShader(Rect.fromCircle(center: moon, radius: 3.1 * r)),
    );
    p.shader = null;
    final random = math.Random(27);
    for (int i = 0; i < 54; i++) {
      final pt = Offset(
        w - width * random.nextDouble() * .76,
        random.nextDouble() * h * .46,
      );
      if ((pt - moon).distance < r * 1.25) continue;
      final rad = .32 + random.nextDouble() * .66;
      c.drawCircle(
        pt,
        rad,
        p..color = Colors.white.withValues(alpha: .32 + rad * .48),
      );
      if (i % 7 == 0) {
        c.drawOval(
          Rect.fromCenter(center: pt, width: rad * 1.1, height: rad * 7),
          p,
        );
        c.drawOval(Rect.fromCenter(center: pt, width: rad * 5, height: rad), p);
      }
    }
    c.drawCircle(
      moon,
      r,
      p..color = dark ? const Color(0xfffdf3e8) : const Color(0xffffedc8),
    );
    c.drawCircle(
      moon,
      r * 1.28,
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = .55
        ..color = const Color(0x70fff3de),
    );
    p.style = PaintingStyle.fill;
    for (int i = 0; i < 6; i++) {
      final cloudX =
          x + r * (i.isEven ? 1 : -1) * (.85 + random.nextDouble() * 1.65);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(cloudX, h * (.4 + i * .027)),
          width: r * (1 + random.nextDouble() * 2.4),
          height: i == 0 ? 1.8 : .9,
        ),
        p..color = const Color(0x61ffe2d5),
      );
    }

    // Several ridges, with an open valley below the moon.
    void ridge(List<(double, double)> pts, Color color) {
      final path = Path()..moveTo(0, h);
      for (final (a, b) in pts) {
        path.lineTo(w - width * (1 - a), h * b);
      }
      path.lineTo(w, h);
      path.close();
      c.drawPath(path, p..color = color);
    }

    ridge([
      (0, .5),
      (.41, .41),
      (.49, .51),
      (.55, .45),
      (.61, .49),
      (.65, .46),
      (.69, .5),
      (.73, .52),
      (.77, .56),
      (.8, .55),
      (.84, .51),
      (.87, .49),
      (.91, .45),
      (.95, .43),
      (.98, .4),
      (1, .41),
    ], dark ? const Color(0xff6f66ae) : const Color(0xffa883cb));
    ridge([
      (0, .61),
      (.42, .56),
      (.53, .58),
      (.63, .53),
      (.67, .555),
      (.72, .57),
      (.78, .63),
      (.85, .6),
      (.9, .545),
      (.93, .54),
      (1, .467),
    ], dark ? const Color(0xff4b438d) : const Color(0xff7c67bc));
    ridge([
      (0, .45),
      (.42, .47),
      (.49, .52),
      (.57, .555),
      (.625, .595),
      (.68, .61),
      (.75, .656),
      (.81, .67),
      (.89, .638),
      (.94, .607),
      (1, .575),
    ], dark ? const Color(0xff343275) : const Color(0xff584ba0));
    final lake = Rect.fromLTWH(0, h * .663, w, h * .337);
    c.drawRect(
      lake,
      p
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0xff9b87c8), Color(0xff343676)]
              : const [Color(0xffc5a8e2), Color(0xff6451b0)],
        ).createShader(lake),
    );
    p.shader = null;
    p.strokeCap = StrokeCap.round;
    for (int i = 0; i < 180; i++) {
      final t = random.nextDouble();
      final xx = w - random.nextDouble() * .52 * width;
      final yy = h * (.665 + .335 * t);
      final lit = (xx - x).abs() < r * (.18 + t * .95);
      c.drawLine(
        Offset(xx, yy),
        Offset(xx + random.nextDouble() * 11 + 1, yy),
        p
          ..strokeWidth = .28 + random.nextDouble() * .7
          ..color = (lit ? const Color(0xffffe2ac) : Colors.white).withValues(
            alpha: lit ? .76 : .21,
          ),
      );
    }
    // A sailing boat and its reflection.
    c.save();
    c.translate(x + r * .56, h * .79);
    c.scale(r / 20);
    c.drawPath(
      Path()
        ..moveTo(-9, -1)
        ..lineTo(9, -1)
        ..lineTo(6, 1.5)
        ..lineTo(-6, 1.5)
        ..close(),
      p..color = const Color(0xff332960),
    );
    c.drawPath(
      Path()
        ..moveTo(1, -19)
        ..quadraticBezierTo(-5, -12, -6, -2)
        ..lineTo(1, -2)
        ..close(),
      p..color = const Color(0xfffff1d4),
    );
    c.drawPath(
      Path()
        ..moveTo(2, -15)
        ..lineTo(7, -2)
        ..lineTo(2, -2)
        ..close(),
      p..color = const Color(0xffffdfb4),
    );
    for (int i = 1; i < 5; i++) {
      c.drawLine(
        Offset(i - 5.0, 2 + i * 1.9),
        Offset(6.0 - i, 2 + i * 1.9),
        p
          ..strokeWidth = .8
          ..color = const Color(0x75ffead9),
      );
    }
    c.restore();
    final bank = dark ? const Color(0xff1d1b47) : const Color(0xff403579);
    ridge([
      (0, .68),
      (.35, .67),
      (.5, .71),
      (.59, .75),
      (.68, .87),
      (.8, 1.02),
      (.85, 1.04),
      (.91, .939),
      (.955, .88),
      (1, .84),
    ], bank);
    for (int i = 0; i < 32; i++) {
      final dx = random.nextDouble() * .086;
      final xx = w - dx * width;
      final yy = h * (.87 + dx * 1.2);
      final height = h * (.025 + random.nextDouble() * .16) * (1 - dx * 7);
      for (int j = 0; j < 3; j++) {
        final root = yy - height * j * .21;
        final b = height * (.15 - .025 * j);
        c.drawPath(
          Path()
            ..moveTo(xx - b, root)
            ..lineTo(xx, root - height * .58)
            ..lineTo(xx + b, root)
            ..close(),
          p..color = bank,
        );
      }
    }
    final ink = dark ? const Color(0xff292252) : const Color(0xff45358b);
    c.drawRect(
      area,
      p
        ..shader = LinearGradient(
          colors: [
            ink,
            ink.withValues(alpha: .95),
            ink.withValues(alpha: .62),
            ink.withValues(alpha: 0),
          ],
          stops: const [0, .29, .53, .76],
        ).createShader(area),
    );
    c.restore();
  }

  @override
  bool shouldRepaint(_Landscape old) => old.dark != dark || old.rtl != rtl;
}
