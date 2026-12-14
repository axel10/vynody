import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/player/ai/custom_ai_protocol.dart';
import 'package:vynody/player/pro/app_channel.dart';

import 'package:vynody/utils/app_icons.dart';
final class CustomProviderConfig {
  const CustomProviderConfig({
    required this.baseUrl,
    required this.apiKey,
    required this.name,
  });

  final String baseUrl;
  final String apiKey;
  final String name;
}

Future<CustomProviderConfig?> showCustomProviderDialog(
  BuildContext context, {
  required String initialBaseUrl,
  required String initialApiKey,
  required String initialName,
}) async {
  return showDialog<CustomProviderConfig>(
    context: context,
    builder: (dialogContext) {
      return CustomProviderConfigDialog(
        initialBaseUrl: initialBaseUrl,
        initialApiKey: initialApiKey,
        initialName: initialName,
      );
    },
  );
}

class CustomProviderConfigDialog extends StatefulWidget {
  const CustomProviderConfigDialog({
    super.key,
    required this.initialBaseUrl,
    required this.initialApiKey,
    required this.initialName,
  });

  final String initialBaseUrl;
  final String initialApiKey;
  final String initialName;

  @override
  State<CustomProviderConfigDialog> createState() =>
      _CustomProviderConfigDialogState();
}

class _CustomProviderConfigDialogState
    extends State<CustomProviderConfigDialog> {
  late final TextEditingController _baseUrlController;
  late final TextEditingController _apiKeyController;
  late final TextEditingController _nameController;
  bool _obscureApiKey = true;
  bool _isTesting = false;
  String _statusText = '';
  bool _statusSuccess = false;

  @override
  void initState() {
    super.initState();
    _baseUrlController = TextEditingController(
      text: widget.initialBaseUrl,
    );
    _apiKeyController = TextEditingController(
      text: widget.initialApiKey,
    );
    _nameController = TextEditingController(
      text: widget.initialName,
    );
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _apiKeyController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    final baseUrl = _baseUrlController.text.trim();
    final apiKey = _apiKeyController.text.trim();
    final l10n = AppLocalizations.of(context)!;
    if (baseUrl.isEmpty || apiKey.isEmpty) {
      setState(() {
        _statusText = l10n.pleaseEnterApiKey;
        _statusSuccess = false;
      });
      return;
    }

    setState(() {
      _isTesting = true;
      _statusText = l10n.testingConnectionProgress;
      _statusSuccess = false;
    });

    try {
      final protocol = resolveCustomAiProtocol(baseUrl);
      if (protocol == CustomAiProtocol.googleAiStudio) {
        final response = await Dio().get(
          CustomAiEndpoints.googleModelsUrl(baseUrl),
          queryParameters: {'key': apiKey},
        );
        if (response.data is Map) {
          final data = response.data as Map;
          final models = data['models'];
          if (models is List) {
            setState(() {
              _isTesting = false;
              _statusSuccess = true;
              _statusText = l10n.connectionSuccessDetectedModels(models.length);
            });
            return;
          }
        }
      } else {
        final response = await Dio().get(
          CustomAiEndpoints.openAiModelsUrl(baseUrl),
          options: Options(headers: {
            'Authorization': 'Bearer $apiKey',
          }),
        );
        if (response.data is Map) {
          final data = response.data as Map;
          final models = data['data'];
          if (models is List) {
            setState(() {
              _isTesting = false;
              _statusSuccess = true;
              _statusText = l10n.connectionSuccessDetectedModels(models.length);
            });
            return;
          }
        }
      }
      setState(() {
        _isTesting = false;
        _statusSuccess = false;
        _statusText = l10n.unexpectedResponseFormat;
      });
    } catch (e) {
      setState(() {
        _isTesting = false;
        _statusSuccess = false;
        _statusText = l10n.connectionTestException(e);
      });
    }
  }

  void _clearAndSave() {
    Navigator.of(context).pop(
      const CustomProviderConfig(baseUrl: '', apiKey: '', name: ''),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(
        AppFeatures.aiCustomProviderOnly
            ? l10n.customLyricsProcessingApi
            : l10n.customApiProvider,
      ),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!AppFeatures.aiCustomProviderOnly)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          children: [
                            Icon(AppIcons.pick(AppIcons.info, Icons.info_outline_rounded),
                                size: 18,
                                color: Theme.of(context).hintColor),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.customProviderOnlyTranslation,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: Theme.of(context).hintColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (!AppFeatures.aiCustomProviderOnly) ...[
                      TextField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: l10n.providerLabel,
                          hintText: 'My Provider',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextField(
                      controller: _baseUrlController,
                      decoration: InputDecoration(
                        labelText: l10n.baseUrl,
                        hintText: AppFeatures.aiCustomProviderOnly
                            ? 'https://api.example.com/v1'
                            : 'https://api.openai.com/v1',
                        border: const OutlineInputBorder(),
                        helperText: AppFeatures.aiCustomProviderOnly
                            ? null
                            : l10n.openaiCompatibleEndpoint,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _apiKeyController,
                      obscureText: _obscureApiKey,
                      enableSuggestions: false,
                      autocorrect: false,
                      decoration: InputDecoration(
                        labelText: l10n.apiKey,
                        hintText: l10n.pleaseEnterApiKeyHint,
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureApiKey
                                ? AppIcons.pick(AppIcons.eyeSlash, Icons.visibility_off_rounded)
                                : AppIcons.pick(AppIcons.eye, Icons.visibility_rounded),
                          ),
                          onPressed: () {
                            setState(() {
                              _obscureApiKey = !_obscureApiKey;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_statusText.isNotEmpty) ...[
              const SizedBox(height: 12),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: _statusSuccess
                        ? Colors.green.withValues(alpha: 0.12)
                        : (_isTesting
                            ? Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest
                            : Colors.red.withValues(alpha: 0.12)),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _statusSuccess
                          ? Colors.green.withValues(alpha: 0.4)
                          : (_isTesting
                              ? Colors.transparent
                              : Colors.red.withValues(alpha: 0.4)),
                    ),
                  ),
                  child: Row(
                    children: [
                      if (_isTesting)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        Icon(
                          _statusSuccess
                              ? AppIcons.pick(AppIcons.checkCircle, Icons.check_circle_outline_rounded)
                              : AppIcons.pick(AppIcons.warning, Icons.error_outline_rounded),
                          size: 18,
                          color: _statusSuccess ? Colors.green : Colors.red,
                        ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _statusText,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: _statusSuccess
                                ? Colors.green
                                : (_isTesting
                                    ? Theme.of(context).colorScheme.onSurface
                                    : Colors.red),
                          ),
                        ),
                      ),
                      if (!_isTesting)
                        InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            setState(() {
                              _statusText = '';
                            });
                          },
                          child: Icon(
                            AppIcons.pick(AppIcons.close, Icons.close),
                            size: 16,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant
                                .withValues(alpha: 0.7),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isTesting
              ? null
              : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: _isTesting ? null : _clearAndSave,
          child: Text(l10n.clear),
        ),
        TextButton.icon(
          onPressed: _isTesting ? null : _testConnection,
          icon: _isTesting
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(AppIcons.pick(AppIcons.gauge, Icons.network_ping_rounded), size: 16),
          label: Text(
            _isTesting ? l10n.testingConnection : l10n.testConnection,
          ),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop(
              CustomProviderConfig(
                baseUrl: _baseUrlController.text.trim(),
                apiKey: _apiKeyController.text.trim(),
                name: AppFeatures.aiCustomProviderOnly
                    ? ''
                    : _nameController.text.trim(),
              ),
            );
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
