import 'package:flutter/material.dart';
import 'package:lingoshelf/config/shared_preference_provider.dart';
import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:lingoshelf/models/book.dart';
import 'package:lingoshelf/providers/book_filters.dart';
import 'package:lingoshelf/widgets/common/reading_horizon.dart';

/// Match the reading-status filter, independent of the current sort order.
Book? continueReadingBook(Iterable<List<Book>> groups) {
  Book? recent;
  for (final book in groups.expand((group) => group)) {
    if (book.isDeleted ||
        !ReadingStatusFilter.reading.matches(book.readingPercentage)) {
      continue;
    }
    if (recent == null || book.updateTime.isAfter(recent.updateTime)) {
      recent = book;
    }
  }
  return recent;
}

class ContinueReadingBanner extends StatelessWidget {
  const ContinueReadingBanner({
    super.key,
    required this.book,
    required this.onOpen,
  });
  final Book book;
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context) {
    final prompt = L10n.of(context).tileContinueReadingTitle;
    final value = book.readingPercentage.clamp(0.0, 1.0).toDouble();
    final percent = '${(value * 100).round()}%';
    final mono = Prefs().eInkMode;
    final accent = mono ? Colors.white : const Color(0xffffe5b0);
    return Semantics(
      button: true,
      label: '$prompt, ${book.title}, $percent',
      onTap: onOpen,
      excludeSemantics: true,
      child: Tooltip(
        message: book.title,
        excludeFromSemantics: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
          child: ReadingHorizon(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onOpen,
                splashColor: Colors.white12,
                child: LayoutBuilder(
                  builder: (context, box) {
                    final wide = box.maxWidth > 500;
                    return Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        wide ? 28 : 20,
                        19,
                        box.maxWidth * (wide ? .36 : .32),
                        18,
                      ),
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.5,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.auto_stories_rounded,
                                  color: accent,
                                  size: 16,
                                ),
                                const SizedBox(width: 7),
                                Flexible(
                                  child: Text(
                                    prompt,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: accent,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 15,
                                  color: accent,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: wide ? 54 : 46,
                              ),
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                heightFactor: 1,
                                child: Text(
                                  book.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontFamily: 'SourceHanSerif',
                                    fontWeight: FontWeight.w700,
                                    height: 1.22,
                                    fontSize: wide ? 26 : 21,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 238),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: LinearProgressIndicator(
                                      value: value,
                                      minHeight: 4,
                                      borderRadius: BorderRadius.circular(6),
                                      color: accent,
                                      backgroundColor: Colors.white24,
                                      stopIndicatorRadius: 0,
                                      trackGap: 0,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    percent,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
