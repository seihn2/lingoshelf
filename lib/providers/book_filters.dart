import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'book_filters.g.dart';

enum ReadingStatusFilter {
  none,
  finished,
  reading,
  notStarted;

  bool matches(double progress) {
    const notStartThreshold = 0.02;
    const finishedThreshold = 0.98;
    return switch (this) {
      none => true,
      finished => progress >= finishedThreshold,
      reading => progress > notStartThreshold && progress < finishedThreshold,
      notStarted => progress <= notStartThreshold,
    };
  }
}

@riverpod
class ReadingStatusFilterNotifier extends _$ReadingStatusFilterNotifier {
  @override
  ReadingStatusFilter build() => ReadingStatusFilter.none;

  void toggle(ReadingStatusFilter status) {
    if (state == status) {
      state = ReadingStatusFilter.none;
    } else {
      state = status;
    }
  }

  void clear() {
    state = ReadingStatusFilter.none;
  }
}
