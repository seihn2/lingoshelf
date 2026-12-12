import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:lingoshelf/widgets/common/shelf_design.dart';
import 'package:lingoshelf/widgets/common/reading_horizon.dart';
import 'package:flutter/material.dart';

class BookshelfTips extends StatelessWidget {
  const BookshelfTips({super.key, this.action});
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return ShelfEmpty(
        icon: Icons.auto_stories_outlined,
        illustration: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 326),
            child: const ReadingHorizon(
                child: SizedBox(
                    height: 124,
                    width: double.infinity,
                    child: Align(
                        alignment: AlignmentDirectional(-.62, 0),
                        child: Icon(Icons.auto_stories_rounded,
                            size: 56, color: Color(0xffffebc9)))))),
        title: l10n.bookshelfTips_1,
        description: l10n.bookshelfTips_2,
        action: action);
  }
}
