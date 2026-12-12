import 'package:lingoshelf/service/reading_fonts.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lingoshelf/widgets/common/container/filled_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lingoshelf/providers/fonts.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:lingoshelf/l10n/generated/L10n.dart';

class FontsSettingPage extends StatelessWidget {
  const FontsSettingPage({super.key});
  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context);
    return DefaultTabController(
        length: 2,
        child: Scaffold(
            appBar: AppBar(
                title: Text(l.downloadFonts),
                bottom: TabBar(
                    tabAlignment: TabAlignment.fill,
                    tabs: [Tab(text: l.fontPicks), Tab(text: l.fontCatalog)])),
            body: const SafeArea(
                top: false,
                child: TabBarView(children: [_Picks(), _Catalog()]))));
  }
}

class _Picks extends StatefulWidget {
  const _Picks();
  @override
  State<_Picks> createState() => _PicksState();
}

class _PicksState extends State<_Picks> with AutomaticKeepAliveClientMixin {
  FontScript? _script;
  bool? _serif;
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final l = L10n.of(context);
    final picks = readingFonts
        .where((font) =>
            (_script == null || font.script == _script) &&
            (_serif == null || font.serif == _serif))
        .toList();
    return Center(
        child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                children: [
                  Wrap(spacing: 6, runSpacing: 5, children: [
                    for (final filter in <bool?>[null, true, false])
                      ChoiceChip(
                          selected: _serif == filter,
                          showCheckmark: false,
                          shape: const StadiumBorder(),
                          side: _serif == filter
                              ? BorderSide.none
                              : BorderSide(color: c.outlineVariant),
                          selectedColor: c.primary,
                          labelStyle: theme.textTheme.labelLarge?.copyWith(
                              color: _serif == filter
                                  ? c.onPrimary
                                  : c.onSurfaceVariant),
                          label: Text(filter == null
                              ? l.fontAllStyles
                              : filter
                                  ? l.fontSerif
                                  : l.fontSans),
                          onSelected: (_) => setState(() => _serif = filter)),
                  ]),
                  SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(children: [
                        for (final script in FontScript.values)
                          TextButton(
                              style: TextButton.styleFrom(
                                  minimumSize: const Size(0, 44),
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 7),
                                  foregroundColor: _script == script
                                      ? c.primary
                                      : c.onSurfaceVariant),
                              onPressed: () => setState(() =>
                                  _script = script == _script ? null : script),
                              child: Row(children: [
                                if (_script == script)
                                  const Icon(Icons.check_rounded, size: 15),
                                Text(script.label(l),
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                            color: _script == script
                                                ? c.primary
                                                : c.onSurfaceVariant,
                                            fontWeight: _script == script
                                                ? FontWeight.bold
                                                : FontWeight.w500)),
                              ])),
                      ])),
                  Padding(
                      padding: const EdgeInsetsDirectional.only(
                          start: 6, top: 2, bottom: 14),
                      child: Text(l.fontHowToUse,
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: c.onSurfaceVariant))),
                  for (final font in picks)
                    _FontCard(key: ValueKey(font.id), font: font),
                ])));
  }
}

class _FontCard extends StatelessWidget {
  const _FontCard({super.key, required this.font});
  final ReadingFont font;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final l = L10n.of(context);
    final model = RemoteFontModel(
        id: font.id,
        name: font.name,
        files: [font.fileName],
        size: font.bytes,
        preview: font.preview,
        desc: font.description(l),
        official: font.home,
        license: LicenseModel(name: 'SIL OFL 1.1', url: font.license));
    final meta = [
      font.script.label(l),
      font.serif ? l.fontSerif : l.fontSans,
      font.size
    ].join('  ·  ');
    return FilledContainer(
        radius: 20,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(font.name,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(meta,
                      style: theme.textTheme.labelSmall
                          ?.copyWith(color: c.primary, letterSpacing: 0)),
                ])),
            IconButton(
                tooltip: l.fontDetails,
                icon: Icon(Icons.info_outline_rounded,
                    color: c.onSurfaceVariant, size: 20),
                onPressed: () => showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                            title: Text(font.name),
                            scrollable: true,
                            content: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(meta),
                                  const SizedBox(height: 10),
                                  Text(model.desc),
                                  const SizedBox(height: 12),
                                  for (final link in [
                                    ('Google Fonts', font.home),
                                    (model.license.name, font.license)
                                  ])
                                    TextButton.icon(
                                        onPressed: () => launchUrlString(
                                            link.$2,
                                            mode:
                                                LaunchMode.externalApplication),
                                        icon: const Icon(
                                            Icons.open_in_new_rounded,
                                            size: 17),
                                        label: Text(link.$1))
                                ]),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: Text(l.close))
                            ]))),
            Consumer(
                builder: (context, ref, _) =>
                    _download(context, ref, model, compact: true)),
          ]),
          Padding(
              padding: const EdgeInsets.only(top: 18, bottom: 13, right: 6),
              child: SvgPicture.asset(font.preview,
                  semanticsLabel: font.script.sample,
                  colorFilter: ColorFilter.mode(c.onSurface, BlendMode.srcIn),
                  height: font.script == FontScript.latin ? 25 : 29,
                  fit: BoxFit.contain,
                  alignment: Alignment.centerLeft)),
          Text(model.desc,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: c.onSurfaceVariant, height: 1.45)),
        ]));
  }
}

class _Catalog extends ConsumerWidget {
  const _Catalog();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(fontsProvider).when(
          data: (fonts) {
            if (fonts.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            return ListView.builder(
              itemCount: fonts.length,
              itemBuilder: (context, index) {
                final font = fonts[index];
                return FilledContainer(
                  margin: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (font.preview.isNotEmpty)
                        CachedNetworkImage(
                          color: Theme.of(context).colorScheme.onSurface,
                          imageUrl: 'https://fonts.anxcye.com/${font.preview}',
                          width: MediaQuery.of(context).size.width,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const Center(
                            child: CircularProgressIndicator(),
                          ),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                        ),
                      const Divider(),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              font.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(font.desc),
                            const SizedBox(height: 8),
                            Wrap(
                              alignment: WrapAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () {
                                    launchUrlString(
                                      font.official,
                                      mode: LaunchMode.externalApplication,
                                    );
                                  },
                                  icon: const Icon(Icons.link),
                                  label: Text(
                                    L10n.of(context).fontOfficialWebsite,
                                    style: TextStyle(
                                      color: Theme.of(context).primaryColor,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () {
                                    launchUrlString(
                                      font.license.url,
                                      mode: LaunchMode.externalApplication,
                                    );
                                  },
                                  icon: const Icon(Icons.link),
                                  label: Text(
                                    font.license.name,
                                    style: TextStyle(
                                      color: Theme.of(context).primaryColor,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Consumer(
                                builder: (context, ref, _) =>
                                    _download(context, ref, font)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Text(L10n.of(context).fontFailedToLoadFonts),
          ),
        );
  }
}

Widget _download(BuildContext context, WidgetRef ref, RemoteFontModel font,
    {bool compact = false}) {
  final l = L10n.of(context);
  final state =
      ref.watch(fontDownloadsProvider.select((items) => items[font.id]));
  final service = ref.read(fontDownloadsProvider.notifier);
  Widget button(IconData icon, String label, VoidCallback? action) {
    if (compact)
      return IconButton.filledTonal(
          icon: Icon(icon, size: 22), tooltip: label, onPressed: action);
    return FilledButton.tonalIcon(
        icon: Icon(icon), onPressed: action, label: Text(label));
  }

  if (font.files.every((file) => service.isDownloaded(font.id, file))) {
    return button(Icons.check_rounded, l.fontDownloaded, null);
  }
  final paused = state?.status == DownloadStatus.paused;
  if (state != null && (paused || state.status == DownloadStatus.downloading)) {
    final text = '${(state.progress * 100).floor()}%';
    final action = paused
        ? () => service.resumeDownload(font)
        : () => service.pauseDownload(font.id);
    final icon = paused ? Icons.play_arrow_rounded : Icons.pause_rounded;
    final label = paused ? l.commonResume : l.commonPause;
    if (compact) {
      return IconButton(
          tooltip: '$label · $text',
          onPressed: action,
          icon: Stack(alignment: Alignment.center, children: [
            SizedBox.square(
                dimension: 31,
                child: CircularProgressIndicator(
                    value: state.progress, strokeWidth: 2)),
            Icon(icon, size: 20)
          ]));
    }
    return Column(children: [
      LinearProgressIndicator(value: state.progress),
      Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text(text),
        button(icon, label, action),
        button(Icons.close_rounded, l.commonCancel,
            () => service.cancelDownload(font.id)),
      ])
    ]);
  }
  final failed = state?.status == DownloadStatus.failed;
  return button(
      failed ? Icons.refresh_rounded : Icons.download_rounded,
      failed
          ? '${l.commonDownloadFailed} · ${l.commonRetry}'
          : l.commonDownload, () async {
    await service.startDownload(font);
    if (context.mounted &&
        ref.read(fontDownloadsProvider)[font.id]?.status ==
            DownloadStatus.failed) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${font.name} · ${l.commonDownloadFailed}')));
    }
  });
}
