import 'package:lingoshelf/widgets/common/anx_dropdown_button.dart';
import 'package:lingoshelf/l10n/generated/L10n.dart';
import 'package:lingoshelf/models/ai_provider.dart';
import 'package:lingoshelf/service/ai/ai_model_service.dart';
import 'package:lingoshelf/widgets/common/anx_button.dart';
import 'package:flutter/material.dart';

/// A dialog that lets the user either type a model name manually or pick one
/// from offline suggestions or a provider's live catalog.
///
/// Returns the selected/entered model string, or `null` if cancelled.
Future<String?> showModelPickerDialog({
  required BuildContext context,
  required AiProvider provider,
  String? currentModel,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _ModelPickerDialog(
      provider: provider,
      currentModel: currentModel,
    ),
  );
}

class _ModelPickerDialog extends StatefulWidget {
  const _ModelPickerDialog({
    required this.provider,
    this.currentModel,
  });

  final AiProvider provider;
  final String? currentModel;

  @override
  State<_ModelPickerDialog> createState() => _ModelPickerDialogState();
}

class _ModelPickerDialogState extends State<_ModelPickerDialog> {
  late TextEditingController _controller;
  List<String>? _fetchedModels;
  String _query = '';
  bool _isFetching = false;
  String? _fetchError;

  bool get _canFetch =>
      widget.provider.protocol.supportsModelListing &&
      widget.provider.hasValidKey &&
      widget.provider.url.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.currentModel ?? '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _fetchModels() async {
    setState(() {
      _isFetching = true;
      _fetchError = null;
      _fetchedModels = null;
    });

    try {
      final apiKey = widget.provider.currentApiKey ?? '';
      final models = await fetchAiModels(
        url: widget.provider.url,
        protocol: widget.provider.protocol,
        apiKey: apiKey,
      );
      if (mounted) {
        setState(() {
          _fetchedModels = models;
          _isFetching = false;
          if (models.isEmpty) {
            _fetchError = L10n.of(context).settingsAiProviderNoModelsFound;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isFetching = false;
          _fetchError = L10n.of(context)
              .settingsAiProviderFetchModelsFailed(e.toString());
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context);
    final available = (_fetchedModels?.isNotEmpty ?? false)
        ? _fetchedModels!
        : modelSuggestions(widget.provider.protocol, widget.provider.url);

    final models =
        available.where((id) => id.toLowerCase().contains(_query)).toList();
    final c = theme.colorScheme;
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      title: Text(l10n.aiModelSwitchTitle),
      contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      content: SizedBox(
          width: 440,
          child: CustomScrollView(
              shrinkWrap: true,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(
                    child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(
                                  controller: _controller,
                                  onChanged: (value) => setState(() =>
                                      _query = value.trim().toLowerCase()),
                                  decoration: InputDecoration(
                                      labelText: l10n.aiModelEnterManually,
                                      filled: true,
                                      fillColor:
                                          c.onSurface.withValues(alpha: .05),
                                      border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          borderSide: BorderSide.none),
                                      suffixIcon: IconButton(
                                          icon: const Icon(Icons.clear_rounded),
                                          tooltip:
                                              MaterialLocalizations.of(context)
                                                  .deleteButtonTooltip,
                                          onPressed: () {
                                            _controller.clear();
                                            setState(() => _query = '');
                                          }))),
                              if (_canFetch)
                                Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: AnxButton(
                                        onPressed:
                                            _isFetching ? null : _fetchModels,
                                        isLoading: _isFetching,
                                        child: Text(l10n
                                            .settingsAiProviderFetchModels))),
                              if (_fetchError != null)
                                Text(_fetchError!,
                                    style: theme.textTheme.bodySmall
                                        ?.copyWith(color: c.error)),
                              if (available.isNotEmpty)
                                Padding(
                                    padding: const EdgeInsets.only(
                                        top: 14, bottom: 6),
                                    child: Text(
                                        models.isEmpty
                                            ? l10n.pickerNoMatches
                                            : (_fetchedModels?.isNotEmpty ??
                                                    false)
                                                ? l10n.aiModelOrSelectBelow
                                                : l10n.builtinModels,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                                color: c.onSurfaceVariant))),
                            ]))),
                SliverList.builder(
                    itemCount: models.length,
                    itemBuilder: (context, index) {
                      final modelId = models[index];
                      return ShelfOptionRow(
                          label: modelId,
                          selected: _controller.text == modelId,
                          onTap: () {
                            FocusScope.of(context).unfocus();
                            setState(() {
                              _controller.text = modelId;
                            });
                          });
                    }),
              ])),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: () {
            final text = _controller.text.trim();
            Navigator.pop(context, text.isEmpty ? null : text);
          },
          child: Text(l10n.commonConfirm),
        ),
      ],
    );
  }
}
