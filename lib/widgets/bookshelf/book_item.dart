import 'package:lingoshelf/config/shared_preference_provider.dart';
import 'package:lingoshelf/enums/book_sync_status.dart';
import 'package:lingoshelf/models/book.dart';
import 'package:lingoshelf/providers/sync_status.dart';
import 'package:lingoshelf/service/book.dart';
import 'package:lingoshelf/widgets/bookshelf/book_bottom_sheet.dart';
import 'package:lingoshelf/widgets/bookshelf/book_cover.dart';
import 'package:lingoshelf/widgets/bookshelf/book_sync_status_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BookItem extends ConsumerWidget {
  const BookItem({super.key, required this.book});

  final Book book;

  static double metadataHeight(TextScaler scaler) =>
      scaler.scale(14) * 2.65 + scaler.scale(12) * 1.35 + 17;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> handleLongPress(BuildContext context) async {
      showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return BookBottomSheet(book: book);
        },
      );
    }

    BookSyncStatusEnum bookSyncStatus =
        ref.watch(syncStatusProvider).whenOrNull(
              data: (data) {
                if (data.downloading.contains(book.id)) {
                  return BookSyncStatusEnum.downloading;
                } else if (data.uploading.contains(book.id)) {
                  return BookSyncStatusEnum.uploading;
                } else if (data.localOnly.contains(book.id)) {
                  return BookSyncStatusEnum.localOnly;
                } else if (data.remoteOnly.contains(book.id)) {
                  return BookSyncStatusEnum.remoteOnly;
                } else if (data.both.contains(book.id)) {
                  return BookSyncStatusEnum.both;
                } else if (data.nonExistent.contains(book.id)) {
                  return BookSyncStatusEnum.nonExistent;
                } else {
                  return BookSyncStatusEnum.checking;
                }
              },
            ) ??
            BookSyncStatusEnum.checking;

    return GestureDetector(
      onTap: () {
        pushToReadingPage(ref, context, book);
      },
      onLongPress: () {
        handleLongPress(context);
      },
      onSecondaryTap: () {
        handleLongPress(context);
      },
      child: LayoutBuilder(
        builder: (context, box) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: (box.maxHeight -
                      metadataHeight(MediaQuery.textScalerOf(context)))
                  .clamp(0.0, box.maxHeight),
              child: Hero(
                tag: book.coverFullPath,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      if (!Prefs().eInkMode)
                        BoxShadow(
                          color: const Color(0x29231B3F),
                          blurRadius: 14,
                          spreadRadius: -3,
                          offset: const Offset(0, 5),
                        ),
                    ],
                  ),
                  child: Row(
                    children: [Expanded(child: BookCover(book: book))],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 9),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                ),
                if (Prefs().webdavStatus)
                  SizedBox(
                    height: 20,
                    width: 20,
                    child: BookSyncStatusIcon(syncStatus: bookSyncStatus),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.25,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (book.readingPercentage >= .98)
                  Icon(
                    Icons.check_circle_rounded,
                    size: 15,
                    color: Theme.of(context).colorScheme.primary,
                  )
                else if (book.readingPercentage > 0) ...[
                  const SizedBox(width: 5),
                  SizedBox.square(
                    dimension: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      value: book.readingPercentage,
                      backgroundColor:
                          Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${(book.readingPercentage * 100).round()}%',
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
