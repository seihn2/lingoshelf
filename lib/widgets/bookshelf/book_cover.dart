import 'dart:io';

import 'package:lingoshelf/config/shared_preference_provider.dart';
import 'package:lingoshelf/models/book.dart';
import 'package:flutter/material.dart';

class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.book,
    this.height,
    this.width,
    this.radius,
  });

  final Book book;
  final double? height;
  final double? width;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final double effectiveRadius = radius ?? 8;
    final BorderRadius borderRadius = BorderRadius.circular(effectiveRadius);
    final File file = File(book.coverFullPath);

    Widget child;

    if (file.existsSync()) {
      child = Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: FileImage(file),
            fit: BoxFit.cover,
          ),
        ),
      );
    } else {
      const inks = [
        Color(0xFF393062),
        Color(0xFF24494A),
        Color(0xFF733E43),
        Color(0xFF3F5076),
        Color(0xFF755335),
        Color(0xFF4A3962),
      ];
      final ink = Prefs().eInkMode
          ? Colors.black
          : inks[book.title.hashCode % inks.length];
      // Stable across platforms and launches. Do not replace embedded cover art.
      final design =
          book.title.runes.fold<int>(0, (a, b) => (a * 31 + b) & 0xffff) >> 4;
      child = LayoutBuilder(builder: (context, bounds) {
        final w = bounds.maxWidth;
        return DecoratedBox(
          decoration: BoxDecoration(
              gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(ink, Colors.white, .15)!, ink],
          )),
          child: CustomPaint(
            painter: _CoverLines(design % 4, Prefs().eInkMode),
            child: Padding(
              padding: EdgeInsets.fromLTRB(w * .135, w * .15, w * .1, w * .1),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (Prefs().showBookTitleOnDefaultCover)
                      Expanded(
                          flex: 3,
                          child: Text(book.title,
                              textScaler: TextScaler.noScaling,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontFamily: 'serif',
                                  fontSize: w * .136,
                                  height: 1.13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white))),
                    const Spacer(),
                    if (Prefs().showAuthorOnDefaultCover &&
                        bounds.maxHeight > w * .65)
                      Text(book.author,
                          maxLines: 1,
                          textScaler: TextScaler.noScaling,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: w * .078,
                              letterSpacing: w * .005,
                              color: Colors.white)),
                  ]),
            ),
          ),
        );
      });
    }

    final RoundedSuperellipseBorder borderShape = RoundedSuperellipseBorder(
      borderRadius: borderRadius,
      side: const BorderSide(
        width: 0.3,
        color: Colors.grey,
      ),
    );

    return SizedBox(
      height: height,
      width: width,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(
          shape: borderShape,
        ),
        child: ClipRSuperellipse(
          borderRadius: borderRadius,
          child: child,
        ),
      ),
    );
  }
}

class _CoverLines extends CustomPainter {
  const _CoverLines(this.variant, this.monochrome);
  final int variant;
  final bool monochrome;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final cream = monochrome ? Colors.white : const Color(0xF5FFE7BC);
    final paint = Paint()..color = cream;
    // Keep artwork below the title area and out of the author line.
    canvas.save();
    canvas.scale(w, h);
    if (variant == 0) {
      // Botanical print.
      for (int i = 0; i < 3; i++) {
        canvas.save();
        canvas.translate(.18 + i * .26, .845);
        canvas.rotate([-.32, .19, .47][i]);
        final height = [.24, .37, .27][i];
        paint
          ..color = cream.withValues(alpha: .72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = .006;
        canvas.drawLine(Offset.zero, Offset(0, -height), paint);
        paint.style = PaintingStyle.fill;
        for (int j = 0; j < 6; j++) {
          final y = -height * (.15 + .15 * j), x = j.isEven ? .105 : -.105;
          final leaf = Path()
            ..moveTo(0, y)
            ..quadraticBezierTo(x * .95, y - .005, x, y - .075)
            ..quadraticBezierTo(x * .25, y - .074, 0, y);
          canvas.drawPath(leaf,
              paint..color = cream.withValues(alpha: j.isEven ? .45 : .72));
        }
        canvas.restore();
      }
    } else if (variant == 1) {
      // A pavilion of nested arches.
      canvas.drawOval(const Rect.fromLTWH(.43, .568, .18, .127), paint);
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = .005;
      for (var i = 0; i < 10; i++) {
        final r = .19 + i * .032;
        canvas.drawPath(
            Path()
              ..moveTo(.52 - r, .807)
              ..lineTo(.52 - r, .69)
              ..cubicTo(
                  .52 - r, .69 - r * .73, .52 + r, .69 - r * .73, .52 + r, .69)
              ..lineTo(.52 + r, .807),
            paint..color = cream.withValues(alpha: .78 - .055 * i));
      }
      canvas.drawLine(
          const Offset(.08, .807), const Offset(1, .807), paint..color = cream);
    } else if (variant == 2) {
      // Cut paper silhouettes.
      canvas.drawOval(const Rect.fromLTWH(.19, .455, .245, .17), paint);
      canvas.drawPath(
          Path()
            ..moveTo(0, .67)
            ..lineTo(.25, .55)
            ..lineTo(.48, .66)
            ..lineTo(.77, .47)
            ..lineTo(1, .63)
            ..lineTo(1, .85)
            ..lineTo(0, .85)
            ..close(),
          paint..color = const Color(0x52ffffff));
      canvas.drawPath(
          Path()
            ..moveTo(0, .57)
            ..lineTo(.58, .76)
            ..lineTo(.89, .61)
            ..lineTo(1, .69)
            ..lineTo(1, .85)
            ..lineTo(0, .85)
            ..close(),
          paint..color = const Color(0x4e1c102a));
      canvas.drawPath(
          Path()
            ..moveTo(0, .80)
            ..lineTo(.3, .65)
            ..lineTo(.7, .795)
            ..lineTo(1, .69)
            ..lineTo(1, .85)
            ..lineTo(0, .85)
            ..close(),
          paint..color = const Color(0x42301127));
    }
    canvas.restore();
    if (variant == 3) {
      canvas.drawCircle(
          Offset(w * .72, h * .53), w * .093, paint..color = cream);
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .005
        ..color = const Color(0x60FFFFFF);
      for (int i = 0; i < 13; ++i) {
        final y = h * (.52 + i * .016);
        canvas.drawPath(
            Path()
              ..moveTo(0, y)
              ..cubicTo(w * .39, y - h * .06, w * .51, y + h * .22, w,
                  y + h * (.065 - .007 * i)),
            paint);
      }
    }
    paint
      ..style = PaintingStyle.fill
      ..color = const Color(0x24000000);
    canvas.drawRect(Rect.fromLTWH(w * .047, 0, w * .018, h), paint);
    canvas.drawRect(Rect.fromLTWH(w * .064, 0, w * .009, h),
        paint..color = const Color(0x33FFFFFF));
  }

  @override
  bool shouldRepaint(_CoverLines oldDelegate) =>
      variant != oldDelegate.variant || monochrome != oldDelegate.monochrome;
}
