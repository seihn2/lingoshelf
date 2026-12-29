import 'package:lingoshelf/widgets/common/reader_layout.dart';
import 'dart:io';
import 'dart:math';

import 'package:lingoshelf/config/shared_preference_provider.dart';
import 'package:lingoshelf/enums/hint_key.dart';
import 'package:lingoshelf/enums/sort_field.dart';
import 'package:lingoshelf/enums/sort_order.dart';
import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:lingoshelf/main.dart';
import 'package:lingoshelf/models/book.dart';
import 'package:lingoshelf/models/tag.dart';
import 'package:lingoshelf/providers/book_list.dart';
import 'package:lingoshelf/providers/book_filters.dart';
import 'package:lingoshelf/providers/tags.dart';
import 'package:lingoshelf/service/book.dart';
import 'package:lingoshelf/page/search/search_page.dart';
import 'package:lingoshelf/utils/get_path/get_temp_dir.dart';
import 'package:lingoshelf/utils/color/hash_color.dart';
import 'package:lingoshelf/utils/platform_utils.dart';
import 'package:lingoshelf/utils/log/common.dart';
import 'package:lingoshelf/widgets/bookshelf/book_bottom_sheet.dart';
import 'package:lingoshelf/widgets/bookshelf/book_folder.dart';
import 'package:lingoshelf/widgets/bookshelf/sync_button.dart';
import 'package:lingoshelf/widgets/bookshelf/book_item.dart';
import 'package:lingoshelf/widgets/bookshelf/continue_reading_banner.dart';
import 'package:lingoshelf/widgets/common/container/filled_container.dart';
import 'package:lingoshelf/widgets/common/tag_chip.dart';
import 'package:lingoshelf/widgets/hint/hint_banner.dart';
import 'package:lingoshelf/widgets/common/anx_segmented_button.dart';
import 'package:lingoshelf/widgets/tips/bookshelf_tips.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import 'package:lingoshelf/utils/toast/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_reorderable_grid_view/widgets/custom_draggable.dart';
import 'package:flutter_reorderable_grid_view/widgets/reorderable_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsx_plus/iconsx_plus.dart';
import 'package:path/path.dart' as p;

class BookshelfPage extends ConsumerStatefulWidget {
  const BookshelfPage({super.key, this.controller});
  final ScrollController? controller;

  @override
  ConsumerState<BookshelfPage> createState() => BookshelfPageState();
}

class BookshelfPageState extends ConsumerState<BookshelfPage>
    with AutomaticKeepAliveClientMixin {
  late final _scrollController = widget.controller ?? ScrollController();
  final _gridViewKey = GlobalKey();
  bool _dragging = false;
  final GlobalKey _sortButtonKey = GlobalKey();
  final GlobalKey _tagButtonKey = GlobalKey();
  final TextEditingController _editTagController = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    if (widget.controller == null) _scrollController.dispose();
    _editTagController.dispose();
    super.dispose();
  }

  Future<File> _copyToTempFile({
    required String sourcePath,
    required String fileName,
  }) async {
    final tempDir = await getAnxTempDir();
    final targetPath = p.join(tempDir.path, fileName);
    final targetFile = File(targetPath);
    if (await targetFile.exists()) {
      await targetFile.delete();
    }
    return File(sourcePath).copy(targetPath);
  }

  Future<void> _importBook() async {
    FilePickerResult? result;
    try {
      result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: true,
      );
    } catch (e) {
      if (!mounted) return;
      AnxToast.show(L10n.of(context).filePickerFailed(e.toString()));
      return;
    }

    if (result == null) {
      return;
    }

    List<PlatformFile> files = result.files;
    AnxLog.info('importBook files: ${files.toString()}');
    List<File> fileList = [];
    // FilePicker on Windows will return files with original path,
    // but on Android it will return files with temporary path.
    // So we need to save the files to the temp directory.
    if (!AnxPlatform.isAndroid) {
      fileList = await Future.wait(
        files.map((file) async {
          return _copyToTempFile(sourcePath: file.path!, fileName: file.name);
        }).toList(),
      );
    } else {
      fileList = files.map((file) => File(file.path!)).toList();
    }

    if (!mounted) return;
    importBookList(fileList, context, ref);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final statusFilter = ref.watch(readingStatusFilterNotifierProvider);
    final selectedTags = ref.watch(tagSelectionProvider);
    final tagsAsync = ref.watch(tagListProvider);

    Widget buildFilterBar() {
      final statusChips = [
        _StatusChip(
          label: L10n.of(context).shelfAll,
          selected: statusFilter == ReadingStatusFilter.none,
          onTap: () {
            ref.read(readingStatusFilterNotifierProvider.notifier).clear();
            ref.read(bookListProvider.notifier).refresh();
          },
        ),
        _StatusChip(
          label: L10n.of(context).bookshelfFilterReading,
          selected: statusFilter == ReadingStatusFilter.reading,
          onTap: () {
            ref
                .read(readingStatusFilterNotifierProvider.notifier)
                .toggle(ReadingStatusFilter.reading);
            ref.read(bookListProvider.notifier).refresh();
          },
        ),
        _StatusChip(
          label: L10n.of(context).bookshelfFilterNotStarted,
          selected: statusFilter == ReadingStatusFilter.notStarted,
          onTap: () {
            ref
                .read(readingStatusFilterNotifierProvider.notifier)
                .toggle(ReadingStatusFilter.notStarted);
            ref.read(bookListProvider.notifier).refresh();
          },
        ),
        _StatusChip(
          label: L10n.of(context).bookshelfFilterFinished,
          selected: statusFilter == ReadingStatusFilter.finished,
          onTap: () {
            ref
                .read(readingStatusFilterNotifierProvider.notifier)
                .toggle(ReadingStatusFilter.finished);
            ref.read(bookListProvider.notifier).refresh();
          },
        ),
      ];

      Future<void> showTagEditDialog(Tag tag) async {
        await TagChip.showEditDialog(
          context: context,
          initialName: tag.name,
          initialColor: tag.color ?? hashColor(tag.name),
          onRename: (newName) async {
            await ref
                .read(tagListProvider.notifier)
                .updateTag(tag.id, newName: newName);
            ref.read(bookListProvider.notifier).refresh();
          },
          onColorChange: (color) async {
            await ref
                .read(tagListProvider.notifier)
                .updateTag(tag.id, color: color);
            ref.read(bookListProvider.notifier).refresh();
          },
          onDelete: () async {
            await ref.read(tagListProvider.notifier).deleteTag(tag.id);
            if (selectedTags.contains(tag.id)) {
              ref.read(tagSelectionProvider.notifier).toggle(tag.id);
            }
            ref.read(bookListProvider.notifier).refresh();
          },
        );
      }

      Future<void> showTagMenu() async {
        final tags = tagsAsync.when(
          data: (value) => value,
          loading: () => const <Tag>[],
          error: (_, __) => const <Tag>[],
        );

        if (!context.mounted) return;

        final renderBox =
            _tagButtonKey.currentContext?.findRenderObject() as RenderBox?;
        final overlay =
            Overlay.of(context).context.findRenderObject() as RenderBox?;
        if (renderBox == null || overlay == null) return;

        final position = RelativeRect.fromRect(
          Rect.fromPoints(
            renderBox.localToGlobal(Offset.zero, ancestor: overlay),
            renderBox.localToGlobal(
              renderBox.size.bottomRight(Offset.zero),
              ancestor: overlay,
            ),
          ),
          Offset.zero & overlay.size,
        );

        final liveSelected = {...selectedTags};

        final boxMaxWidth = min(MediaQuery.of(context).size.width - 16, 500.0);

        await showMenu<int>(
          color: Colors.transparent,
          shadowColor: Colors.transparent,
          context: context,
          position: position,
          constraints: BoxConstraints(maxHeight: 360, maxWidth: boxMaxWidth),
          items: [
            PopupMenuItem<int>(
              enabled: false,
              padding: EdgeInsets.zero,
              child: Align(
                alignment: Alignment.topRight,
                child: FilledContainer(
                  constraints: BoxConstraints(
                    maxHeight: 340,
                    maxWidth: boxMaxWidth,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  child: StatefulBuilder(
                    builder: (context, setStateMenu) {
                      return SingleChildScrollView(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (tags.isEmpty)
                              Text(
                                L10n.of(context).tagsEmptyHint,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            // "No tag" virtual option - only show when there are tags
                            if (tags.isNotEmpty)
                              TagChip(
                                label: L10n.of(context).noTagFilter,
                                color: Colors.grey,
                                selected: liveSelected.contains(kNoTagFilterId),
                                onTap: () {
                                  setStateMenu(() {
                                    if (liveSelected.contains(kNoTagFilterId)) {
                                      liveSelected.remove(kNoTagFilterId);
                                    } else {
                                      // Mutual exclusion: clear other tags when selecting "no tag"
                                      liveSelected.clear();
                                      liveSelected.add(kNoTagFilterId);
                                    }
                                  });
                                  ref
                                      .read(tagSelectionProvider.notifier)
                                      .toggle(kNoTagFilterId);
                                  ref.read(bookListProvider.notifier).refresh();
                                },
                                dense: false,
                              ),
                            for (final tag in tags)
                              TagChip(
                                label: tag.name,
                                color: tag.color,
                                selected: liveSelected.contains(tag.id),
                                onTap: () {
                                  setStateMenu(() {
                                    if (liveSelected.contains(tag.id)) {
                                      liveSelected.remove(tag.id);
                                    } else {
                                      // Mutual exclusion: clear "no tag" when selecting a regular tag
                                      liveSelected.remove(kNoTagFilterId);
                                      liveSelected.add(tag.id);
                                    }
                                  });
                                  ref
                                      .read(tagSelectionProvider.notifier)
                                      .toggle(tag.id);
                                  ref.read(bookListProvider.notifier).refresh();
                                },
                                onLongPress: () {
                                  Navigator.of(context).pop();
                                  Future.microtask(
                                    () => showTagEditDialog(tag),
                                  );
                                },
                                dense: false,
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      }

      final selectedTagWidgets = tagsAsync.when(
        data: (tags) {
          final tagMap = {for (final t in tags) t.id: t};
          final List<Widget> chips = [];

          // Display "no tag" chip
          if (selectedTags.contains(kNoTagFilterId)) {
            chips.add(
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: TagChip(
                  label: L10n.of(context).noTagFilter,
                  color: Colors.grey,
                  selected: true,
                  onTap: () {
                    ref
                        .read(tagSelectionProvider.notifier)
                        .toggle(kNoTagFilterId);
                    ref.read(bookListProvider.notifier).refresh();
                  },
                  dense: true,
                ),
              ),
            );
          }

          // Display regular tag chips
          chips.addAll(
            selectedTags
                .where((id) => id != kNoTagFilterId)
                .map((id) => tagMap[id])
                .whereType<Tag>()
                .map(
                  (tag) => Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: TagChip(
                      label: tag.name,
                      color: tag.color,
                      selected: true,
                      onTap: () {
                        ref.read(tagSelectionProvider.notifier).toggle(tag.id);
                        ref.read(bookListProvider.notifier).refresh();
                      },
                      dense: true,
                    ),
                  ),
                ),
          );

          return Row(children: chips);
        },
        loading: () => const SizedBox.shrink(),
        error: (_, __) => const SizedBox.shrink(),
      );

      return Container(
        height: max(
          49.0,
          MediaQuery.textScalerOf(context).scale(14) * 1.3 + 24,
        ),
        color: Colors.transparent,
        padding: const EdgeInsets.fromLTRB(17, 0, 10, 1),
        child: Row(
          children: [
            Expanded(
              child: LayoutBuilder(builder: (context, space) {
                final labelWidths = statusChips.fold<double>(0, (sum, chip) {
                  final painter = TextPainter(
                      text: TextSpan(
                          text: chip.label,
                          style: DefaultTextStyle.of(context).style.copyWith(
                              fontSize: 14, fontWeight: FontWeight.w700)),
                      textScaler: MediaQuery.textScalerOf(context),
                      textDirection: Directionality.of(context),
                      maxLines: 1)
                    ..layout();
                  final width = painter.width.ceilToDouble();
                  painter.dispose();
                  return sum +
                      width +
                      (MediaQuery.sizeOf(context).width <= 375 ? 21 : 27);
                });
                final compact = labelWidths > space.maxWidth;
                final active = statusChips.firstWhere((c) => c.selected,
                    orElse: () => statusChips.first);
                return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: [
                      if (!compact)
                        ...statusChips
                      else
                        PopupMenuButton<int>(
                          tooltip: active.label,
                          initialValue: statusChips.indexOf(active),
                          onSelected: (i) => statusChips[i].onTap(),
                          itemBuilder: (ctx) => [
                            for (final (i, c) in statusChips.indexed)
                              CheckedPopupMenuItem<int>(
                                  value: i,
                                  checked: c.selected,
                                  child: Text(c.label))
                          ],
                          child: Container(
                            constraints: BoxConstraints(
                                minHeight: 44,
                                maxWidth: max(60, space.maxWidth)),
                            padding: const EdgeInsets.symmetric(horizontal: 9),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest),
                            child:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              Flexible(
                                  child: Text(active.label,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold))),
                              const Icon(Icons.expand_more)
                            ]),
                          ),
                        ),
                      selectedTagWidgets,
                    ]));
              }),
            ),
            IconButton(
              key: _tagButtonKey,
              visualDensity: VisualDensity.compact,
              icon: Badge(
                isLabelVisible: selectedTags.isNotEmpty,
                child: const Icon(Icons.sell_outlined, size: 20),
              ),
              tooltip: L10n.of(context).bookshelfFilterTagsTooltip,
              onPressed: showTagMenu,
            ),
            IconButton(
              key: _sortButtonKey,
              icon: const Icon(Icons.tune_rounded, size: 21),
              tooltip: L10n.of(context).bookshelfSort,
              visualDensity: VisualDensity.compact,
              onPressed: () {
                final anchor = _sortButtonKey.currentContext?.findRenderObject()
                    as RenderBox?;
                final overlay = Overlay.of(context).context.findRenderObject()
                    as RenderBox?;
                if (anchor == null || overlay == null) return;
                final at = anchor.localToGlobal(
                  Offset(0, anchor.size.height),
                  ancestor: overlay,
                );
                showMenu(
                  context: context,
                  position: RelativeRect.fromRect(
                    at & Size(anchor.size.width, 0),
                    Offset.zero & overlay.size,
                  ),
                  items: [
                    for (var sortField in SortFieldEnum.values)
                      PopupMenuItem(
                        child: Text(
                          sortField.getL10n(context),
                          style: TextStyle(
                            color: sortField == Prefs().sortField
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        onTap: () {
                          Prefs().sortField = sortField;
                          ref.read(bookListProvider.notifier).refresh();
                        },
                      ),
                    PopupMenuItem(
                      enabled: false,
                      child: StatefulBuilder(
                        builder: (_, setState) {
                          return Row(
                            children: [
                              Expanded(
                                child: AnxSegmentedButton<SortOrderEnum>(
                                  onSelectionChanged: (value) {
                                    Prefs().sortOrder = value.first;
                                    ref
                                        .read(bookListProvider.notifier)
                                        .refresh();
                                    setState(() {});
                                  },
                                  segments: SortOrderEnum.values
                                      .map(
                                        (e) => SegmentButtonItem(
                                          value: e,
                                          label: e.getL10n(
                                            navigatorKey.currentContext!,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  selected: {Prefs().sortOrder},
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      );
    }

    void handleBottomSheet(BuildContext context, Book book) {
      showBottomSheet(
        context: context,
        builder: (context) => BookBottomSheet(book: book),
      );
    }

    List<int> lockedIndices = [];

    Widget buildBookshelfBody = ref.watch(bookListProvider).when(
          data: (books) {
            final resume =
                statusFilter == ReadingStatusFilter.none && selectedTags.isEmpty
                    ? continueReadingBook(books)
                    : null;
            for (int i = 0; i < books.length; i++) {
              // folder can't be dragged
              if (books[i].length != 1) {
                lockedIndices.add(i);
              }
            }
            return books.isEmpty
                ? Column(
                    children: [
                      buildFilterBar(),
                      Expanded(
                        child: BookshelfTips(
                          action: FilledButton.icon(
                            onPressed: statusFilter ==
                                        ReadingStatusFilter.none &&
                                    selectedTags.isEmpty
                                ? _importBook
                                : () {
                                    ref
                                        .read(
                                          readingStatusFilterNotifierProvider
                                              .notifier,
                                        )
                                        .clear();
                                    for (final id in selectedTags.toList()) {
                                      ref
                                          .read(tagSelectionProvider.notifier)
                                          .toggle(id);
                                    }
                                    ref
                                        .read(bookListProvider.notifier)
                                        .refresh();
                                  },
                            icon: Icon(
                              statusFilter == ReadingStatusFilter.none &&
                                      selectedTags.isEmpty
                                  ? Icons.add_rounded
                                  : Icons.filter_alt_off_outlined,
                            ),
                            label: Text(
                              statusFilter == ReadingStatusFilter.none &&
                                      selectedTags.isEmpty
                                  ? L10n.of(context).shelfImport
                                  : L10n.of(context).shelfAll,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : ReorderableBuilder(
                    // lock all index of books
                    lockedIndices: lockedIndices,
                    enableDraggable: true,
                    longPressDelay: const Duration(milliseconds: 300),
                    onReorder: (ReorderedListFunction reorderedListFunction) {},
                    scrollController: _scrollController,
                    onDragStarted: (index) {
                      if (books[index].length == 1) {
                        handleBottomSheet(context, books[index].first);
                        // add other books to lockedIndices
                        for (int i = 0; i < books.length; i++) {
                          if (i != index) {
                            lockedIndices.add(i);
                          }
                        }
                      }
                    },
                    onDragEnd: (index) {
                      // remove all books from lockedIndices
                      lockedIndices = [];
                      for (int i = 0; i < books.length; i++) {
                        if (books[i].length != 1) {
                          lockedIndices.add(i);
                        }
                      }
                      setState(() {});
                    },
                    children: [
                      ...books.map((book) {
                        final topLevelKey = ValueKey<String>(
                          book.first.id.toString(),
                        );
                        return book.length == 1
                            ? CustomDraggable(
                                key: topLevelKey,
                                data: book.first,
                                child: BookFolder(books: book),
                              )
                            : BookFolder(key: topLevelKey, books: book);
                      }),
                    ],
                    builder: (children) {
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final scaler = MediaQuery.textScalerOf(context);
                          final layout = ReaderLayout(
                              constraints.biggest, scaler.scale(16) / 16);
                          final columns =
                              layout.columns(Prefs().bookCoverWidth);
                          final width = max(
                              1.0,
                              (constraints.maxWidth -
                                      2 * layout.gutter -
                                      (columns - 1) * layout.gap) /
                                  columns);
                          final meta = BookItem.metadataHeight(scaler);
                          return CustomScrollView(
                            key: _gridViewKey,
                            controller: _scrollController,
                            slivers: [
                              if (resume != null &&
                                  constraints.maxHeight >= 405)
                                SliverToBoxAdapter(
                                  child: ContinueReadingBanner(
                                    book: resume,
                                    onOpen: () =>
                                        pushToReadingPage(ref, context, resume),
                                  ),
                                ),
                              if (constraints.maxHeight < 330)
                                SliverToBoxAdapter(child: buildFilterBar())
                              else
                                SliverLayoutBuilder(
                                    builder: (context, geometry) =>
                                        PinnedHeaderSliver(
                                            child: ColoredBox(
                                                color: geometry.scrollOffset > 0
                                                    ? Theme.of(context)
                                                        .colorScheme
                                                        .surface
                                                    : Colors.transparent,
                                                child: buildFilterBar()))),
                              if (books.length > 1 &&
                                  constraints.maxHeight > 345)
                                SliverToBoxAdapter(
                                  child: HintBanner(
                                    icon: const Icon(Icons.copy),
                                    hintKey: HintKey.dragAndDropToCreateFolder,
                                    margin: const EdgeInsets.fromLTRB(
                                      20,
                                      5,
                                      20,
                                      0,
                                    ),
                                    child: Text(
                                      L10n.of(context)
                                          .dragAndDropToCreateFolderHint,
                                    ),
                                  ),
                                ),
                              SliverPadding(
                                padding: EdgeInsets.fromLTRB(
                                  layout.gutter,
                                  13,
                                  layout.gutter,
                                  Prefs().autoHideBottomBar && !Prefs().eInkMode
                                      ? 116
                                      : 24,
                                ),
                                sliver: SliverGrid(
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    mainAxisExtent: width * 1.42 + meta,
                                    mainAxisSpacing: 20,
                                    crossAxisSpacing: layout.gap,
                                  ),
                                  delegate: SliverChildListDelegate(children),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text(error.toString())),
        );

    Widget body = Column(
      children: [
        Expanded(
          child: DropTarget(
            onDragDone: (detail) async {
              List<File> files = [];
              for (var file in detail.files) {
                files.add(
                  await _copyToTempFile(
                    sourcePath: file.path,
                    fileName: file.name,
                  ),
                );
              }
              if (!context.mounted) return;
              importBookList(files, context, ref);
              setState(() {
                _dragging = false;
              });
            },
            onDragEntered: (detail) {
              setState(() {
                _dragging = true;
              });
            },
            onDragExited: (detail) {
              setState(() {
                _dragging = false;
              });
            },
            child: Stack(
              children: [
                buildBookshelfBody,
                if (_dragging)
                  Container(
                    color: Theme.of(context).colorScheme.surface.withAlpha(90),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            EvaIcons.arrowhead_down_outline,
                            size: 48,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                          Text(
                            L10n.of(context).bookshelfDragging,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );

    final colors = Theme.of(context).colorScheme;
    final l10n = L10n.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        toolbarHeight: 65,
        titleSpacing: 19,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.asset(
                'assets/icon/lingoshelf.png',
                width: 32,
                height: 32,
                cacheWidth: 128,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  l10n.appName,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.8,
                    color: colors.onSurface,
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.searchBooksOrNotes,
            icon: const Icon(Icons.search_rounded),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const SearchPage())),
          ),
          if (Prefs().webdavStatus) const SyncButton(),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, end: 14),
            child: IconButton.filled(
              tooltip: l10n.shelfImport,
              icon: Icon(Icons.add_rounded, color: colors.onPrimary, size: 25),
              style: IconButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _importBook,
            ),
          ),
        ],
      ),
      body: body,
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(end: 3, top: 4, bottom: 4),
          child: AnimatedContainer(
            duration: Duration(milliseconds: Prefs().eInkMode ? 0 : 160),
            padding: EdgeInsets.symmetric(
                horizontal: MediaQuery.sizeOf(context).width <= 375 ? 8 : 11,
                vertical: 7),
            decoration: BoxDecoration(
              color: selected
                  ? colors.primary.withValues(
                      alpha: Prefs().eInkMode ? 1 : .105,
                    )
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 14,
                height: 1.24,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? (Prefs().eInkMode ? Colors.white : colors.primary)
                    : colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
