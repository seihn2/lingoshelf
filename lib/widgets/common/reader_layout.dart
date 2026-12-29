import 'dart:math' as math;
import 'package:flutter/widgets.dart';

/// Both metrics are applied by Android when it creates a native WebView.
/// Window resizing and keyboard insets should only reflow the existing book.
typedef ReaderSurfaceScale = ({double density, double textSize});

ReaderSurfaceScale readerSurfaceScaleOf(BuildContext context) => (
      density: MediaQuery.devicePixelRatioOf(context),
      textSize: MediaQuery.textScalerOf(context).scale(16),
    );

/// Size decisions are in logical pixels. The same panel can have a different
/// usable width in split screen, after rotation or with a larger system font.
class ReaderLayout {
  const ReaderLayout(this.size, this.scale);
  final Size size;
  final double scale;

  factory ReaderLayout.of(BuildContext context) {
    final media = MediaQuery.of(context);
    return ReaderLayout(
      Size(
          math.max(0, media.size.width - media.padding.horizontal),
          math.max(
              0,
              media.size.height -
                  media.viewInsets.bottom -
                  media.padding.vertical)),
      media.textScaler.scale(16) / 16,
    );
  }
  bool get sideBySide => size.width >= math.max(720, 540 * scale.clamp(1, 1.8));
  bool get rail =>
      size.width >= math.max(660, 490 * scale.clamp(1, 1.8)) &&
      size.height >= 420;
  bool get stacked => size.height >= 610;
  double get chatWidth =>
      math.max(0, math.min(size.width * .58, size.width - 330));
  double get chatHeight =>
      math.max(0, math.min(size.height * .54, size.height - 240));
  double get gutter => size.width < 365
      ? 12
      : size.width >= 950
          ? 28
          : 20;
  double get gap => size.width < 365 ? 14 : 20;
  int columns(double requestedWidth) {
    final w =
        requestedWidth.isFinite && requestedWidth > 0 ? requestedWidth : 148.0;
    final minimum = math.max(108.0, 94 * scale.clamp(1, 2));
    final target = math.max(minimum, w.clamp(100, 340) - gap);
    final available = math.max(0, size.width - 2 * gutter + gap);
    return (available / (target + gap)).floor().clamp(1, 12);
  }
}
