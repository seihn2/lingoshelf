import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:flutter/material.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

class DropdownItem<T> {
  const DropdownItem(
      {required this.value,
      required this.label,
      this.icon,
      this.subtitle,
      this.badge,
      this.keywords = ''});

  final T value;
  final String label;
  final Widget? icon;
  final String? subtitle;
  final String? badge;
  final String keywords;
}

/// A controlled field. Opening a picker never commits or changes the selection.
class AnxDropdownButton<T> extends StatelessWidget {
  const AnxDropdownButton({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    required this.title,
    this.label,
    this.helper,
    this.dense = false,
    this.prefix,
  });

  final List<DropdownItem<T>> items;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final String title;
  final String? label;
  final String? helper;
  final bool dense;
  final Widget? prefix;

  @override
  Widget build(BuildContext context) {
    final current = items.where((item) => item.value == value).firstOrNull;
    return ShelfChoiceField(
      title: title,
      label: label,
      helper: helper,
      dense: dense,
      prefix: prefix,
      text: current?.label ?? value?.toString() ?? '—',
      onTap: items.isEmpty || onChanged == null
          ? null
          : () async {
              final next = await showShelfPicker(context,
                  title: title, items: items, value: value);
              if (context.mounted && next != null) onChanged?.call(next);
            },
    );
  }
}

class ShelfChoiceField extends StatelessWidget {
  const ShelfChoiceField(
      {super.key,
      required this.title,
      required this.text,
      required this.onTap,
      this.label,
      this.helper,
      this.prefix,
      this.dense = false,
      this.multiline = false});
  final String title;
  final String text;
  final VoidCallback? onTap;
  final String? label;
  final String? helper;
  final Widget? prefix;
  final bool dense;
  final bool multiline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final disabled = onTap == null;
    final accent = disabled ? theme.disabledColor : colors.primary;
    final shape = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(dense ? 12 : 14),
        side: BorderSide(
            color: colors.primary == Colors.black
                ? Colors.black
                : colors.outlineVariant));
    return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null) ...[
            Text(label!,
                style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.onSurface, fontWeight: FontWeight.w600)),
            const SizedBox(height: 7),
          ],
          Semantics(
              button: true,
              enabled: !disabled,
              label: title,
              value: text,
              excludeSemantics: true,
              onTap: onTap,
              child: Material(
                shape: shape,
                color: Color.alphaBlend(colors.primary.withValues(alpha: .038),
                    colors.surfaceContainer),
                child: InkWell(
                    customBorder: shape,
                    onTap: onTap,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: dense ? 42 : 50),
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                            dense ? 9 : 14, 9, dense ? 5 : 11, 9),
                        child: Row(children: [
                          if (prefix != null) ...[
                            IconTheme(
                                data: IconThemeData(size: 19, color: accent),
                                child: prefix!),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                              child: Text(text,
                                  maxLines: multiline ? null : 1,
                                  overflow: multiline
                                      ? TextOverflow.visible
                                      : TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                      fontSize: dense ? 13 : 15,
                                      fontWeight: FontWeight.w500,
                                      color: disabled
                                          ? theme.disabledColor
                                          : colors.onSurface,
                                      height: 1.35))),
                          const SizedBox(width: 4),
                          Icon(Icons.keyboard_arrow_down_rounded,
                              size: dense ? 18 : 21, color: accent),
                        ]),
                      ),
                    )),
              )),
          if (helper != null && helper!.isNotEmpty) ...[
            const SizedBox(height: 7),
            Text(helper!,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant, height: 1.5)),
          ],
        ]);
  }
}

Future<T?> showShelfPicker<T>(
  BuildContext context, {
  required String title,
  required List<DropdownItem<T>> items,
  T? value,
}) async {
  final result =
      await _pick(context, title, items, [if (value != null) value], false);
  return result?.firstOrNull;
}

Future<List<T>?> showShelfMultiPicker<T>(
  BuildContext context, {
  required String title,
  required List<DropdownItem<T>> items,
  required List<T> values,
}) =>
    _pick(context, title, items, values, true);

Future<List<T>?> _pick<T>(BuildContext context, String title,
    List<DropdownItem<T>> items, List<T> values, bool multiple) {
  final colors = Theme.of(context).colorScheme;
  final wide = MediaQuery.sizeOf(context).width >= 680;
  final panel = PointerInterceptor(
      child: _ChoicePanel(
          title: title,
          items: items,
          values: values,
          multiple: multiple,
          wide: wide));
  if (wide) {
    return showDialog<List<T>>(
        context: context,
        builder: (_) => Dialog(
            backgroundColor: colors.surfaceContainer,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            clipBehavior: Clip.antiAlias,
            child: SizedBox(width: 440, child: panel)));
  }
  return showModalBottomSheet<List<T>>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: colors.surfaceContainer,
      showDragHandle: false,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      clipBehavior: Clip.antiAlias,
      builder: (sheet) => Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom),
          child: SafeArea(top: false, child: panel)));
}

class _ChoicePanel<T> extends StatefulWidget {
  const _ChoicePanel(
      {required this.items,
      required this.title,
      required this.values,
      required this.multiple,
      required this.wide});
  final List<DropdownItem<T>> items;
  final String title;
  final List<T> values;
  final bool multiple;
  final bool wide;
  @override
  State<_ChoicePanel<T>> createState() => _ChoicePanelState<T>();
}

class _ChoicePanelState<T> extends State<_ChoicePanel<T>> {
  late final _selected = widget.values.toSet();
  final _scroll = ScrollController();
  String _query = '';
  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final search = widget.items.length > 9;
    final items = _query.isEmpty
        ? widget.items
        : widget.items
            .where((e) => [e.label, e.subtitle ?? '', e.keywords]
                .any((s) => s.toLowerCase().contains(_query)))
            .toList();
    final scaled = MediaQuery.textScalerOf(context).scale(16);
    final header = Column(mainAxisSize: MainAxisSize.min, children: [
      if (!widget.wide)
        Container(
            width: 36,
            height: 4,
            margin: const EdgeInsets.only(top: 10, bottom: 7),
            decoration: BoxDecoration(
                color: colors.outlineVariant,
                borderRadius: BorderRadius.circular(8))),
      Padding(
          padding:
              EdgeInsetsDirectional.fromSTEB(22, widget.wide ? 12 : 0, 10, 6),
          child: Row(children: [
            Expanded(
                child: Text(widget.title,
                    style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -.2))),
            if (widget.multiple)
              TextButton(
                  onPressed: _selected.isEmpty
                      ? null
                      : () => Navigator.pop(context, _selected.toList()),
                  child: Text(l.commonSave)),
            IconButton(
                tooltip: l.close,
                onPressed: () => Navigator.pop(context),
                icon: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.onSurface.withValues(alpha: .065)),
                    child: Icon(Icons.close_rounded,
                        size: 18, color: colors.onSurfaceVariant))),
          ])),
      if (search)
        Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              onChanged: (s) {
                if (_scroll.hasClients) _scroll.jumpTo(0);
                setState(() => _query = s.toLowerCase().trim());
              },
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  hintText: MaterialLocalizations.of(context).searchFieldLabel,
                  fillColor: colors.onSurface.withValues(alpha: .05),
                  prefixIcon: const Icon(Icons.search_rounded, size: 21),
                  border: OutlineInputBorder(
                      borderSide: BorderSide.none,
                      borderRadius: BorderRadius.circular(14))),
            )),
    ]);
    return ConstrainedBox(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .84),
        child: LayoutBuilder(builder: (context, space) {
          // With a landscape keyboard or very large type the heading scrolls
          // with the list so the last option and the save button stay reachable.
          final pinned = space.maxHeight >= (search ? 210 : 150) + scaled * 3;
          final list = Scrollbar(
              controller: _scroll,
              child: CustomScrollView(
                  controller: _scroll,
                  shrinkWrap: true,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    if (!pinned) SliverToBoxAdapter(child: header),
                    if (items.isEmpty)
                      SliverToBoxAdapter(
                          child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(l.pickerNoMatches,
                                  textAlign: TextAlign.center))),
                    SliverPadding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                        sliver: SliverList.builder(
                            itemCount: items.length,
                            itemBuilder: (context, i) {
                              final item = items[i];
                              final active = _selected.contains(item.value);
                              return ShelfOptionRow(
                                  label: item.label,
                                  subtitle: item.subtitle,
                                  icon: item.icon,
                                  badge: item.badge,
                                  selected: active,
                                  onTap: () {
                                    if (!widget.multiple) {
                                      Navigator.of(context)
                                          .pop(<T>[item.value]);
                                      return;
                                    }
                                    setState(() {
                                      if (active) {
                                        _selected.remove(item.value);
                                      } else {
                                        _selected.add(item.value);
                                      }
                                    });
                                  });
                            })),
                  ]));
          return Column(mainAxisSize: MainAxisSize.min, children: [
            if (pinned) header,
            Flexible(child: list),
          ]);
        }));
  }
}

class ShelfOptionRow extends StatelessWidget {
  const ShelfOptionRow(
      {super.key,
      required this.label,
      required this.selected,
      required this.onTap,
      this.icon,
      this.subtitle,
      this.badge});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? icon;
  final String? subtitle;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final accent = c.primary;
    final tint = accent.withValues(
        alpha: theme.brightness == Brightness.dark ? 0.16 : 0.10);
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Semantics(
            selected: selected,
            button: true,
            child: Material(
                color: selected ? tint : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(15),
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 54),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        child: Row(children: [
                          if (icon != null) ...[
                            IconTheme(
                                data: IconThemeData(
                                    color:
                                        selected ? accent : c.onSurfaceVariant,
                                    size: 21),
                                child: icon!),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 9,
                                    runSpacing: 4,
                                    children: [
                                      Text(label,
                                          style: theme.textTheme.bodyLarge
                                              ?.copyWith(
                                                  fontSize: 15,
                                                  height: 1.35,
                                                  color: selected
                                                      ? accent
                                                      : c.onSurface,
                                                  fontWeight: selected
                                                      ? FontWeight.w600
                                                      : FontWeight.w500)),
                                      if (badge != null)
                                        Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 7, vertical: 3),
                                            decoration: BoxDecoration(
                                                color: selected
                                                    ? c.surfaceContainer
                                                    : tint,
                                                borderRadius:
                                                    BorderRadius.circular(7)),
                                            child: Text(badge!,
                                                style: theme
                                                    .textTheme.labelSmall
                                                    ?.copyWith(
                                                        color: accent,
                                                        fontWeight:
                                                            FontWeight.w600))),
                                    ]),
                                if (subtitle != null &&
                                    subtitle!.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(subtitle!,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                              color: c.onSurfaceVariant)),
                                ],
                              ])),
                          const SizedBox(width: 12),
                          if (selected)
                            Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle, color: accent),
                                child: Icon(Icons.check_rounded,
                                    size: 16, color: c.onPrimary))
                          else
                            const SizedBox(width: 22),
                        ]),
                      )),
                ))));
  }
}
