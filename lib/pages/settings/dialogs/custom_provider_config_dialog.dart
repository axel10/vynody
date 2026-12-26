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
    this.protocolOverride = CustomAiProtocolOverride.auto,
    this.openAiAudioFormat = CustomOpenAiAudioFormat.file,
    this.geminiAudioUploadMode = CustomGeminiAudioUploadMode.inlineData,
  });

  final String baseUrl;
  final String apiKey;
  final String name;
  final CustomAiProtocolOverride protocolOverride;
  final CustomOpenAiAudioFormat openAiAudioFormat;
  final CustomGeminiAudioUploadMode geminiAudioUploadMode;
}

Future<CustomProviderConfig?> showCustomProviderDialog(
  BuildContext context, {
  required String initialBaseUrl,
  required String initialApiKey,
  required String initialName,
  bool isEditing = false,
  CustomAiProtocolOverride initialProtocolOverride =
      CustomAiProtocolOverride.auto,
  CustomOpenAiAudioFormat initialOpenAiAudioFormat =
      CustomOpenAiAudioFormat.file,
  CustomGeminiAudioUploadMode initialGeminiAudioUploadMode =
      CustomGeminiAudioUploadMode.inlineData,
}) async {
  return showDialog<CustomProviderConfig>(
    context: context,
    builder: (dialogContext) {
      return CustomProviderConfigDialog(
        initialBaseUrl: initialBaseUrl,
        initialApiKey: initialApiKey,
        initialName: initialName,
        isEditing: isEditing,
        initialProtocolOverride: initialProtocolOverride,
        initialOpenAiAudioFormat: initialOpenAiAudioFormat,
        initialGeminiAudioUploadMode: initialGeminiAudioUploadMode,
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
    this.isEditing = false,
    this.initialProtocolOverride = CustomAiProtocolOverride.auto,
    this.initialOpenAiAudioFormat = CustomOpenAiAudioFormat.file,
    this.initialGeminiAudioUploadMode = CustomGeminiAudioUploadMode.inlineData,
  });

  final String initialBaseUrl;
  final String initialApiKey;
  final String initialName;
  final bool isEditing;
  final CustomAiProtocolOverride initialProtocolOverride;
  final CustomOpenAiAudioFormat initialOpenAiAudioFormat;
  final CustomGeminiAudioUploadMode initialGeminiAudioUploadMode;

  @override
  State<CustomProviderConfigDialog> createState() =>
      _CustomProviderConfigDialogState();
}

class _CustomProviderConfigDialogState
    extends State<CustomProviderConfigDialog> {
  late final TextEditingController _baseUrlController;
  late final TextEditingController _apiKeyController;
  late final TextEditingController _nameController;
  late CustomAiProtocolOverride _protocolOverride;
  late CustomOpenAiAudioFormat _openAiAudioFormat;
  late CustomGeminiAudioUploadMode _geminiAudioUploadMode;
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
    _protocolOverride = widget.initialProtocolOverride;
    _openAiAudioFormat = widget.initialOpenAiAudioFormat;
    _geminiAudioUploadMode = widget.initialGeminiAudioUploadMode;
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
      final protocol = resolveCustomAiProtocol(
        baseUrl,
        protocolOverride: _protocolOverride,
      );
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(
        widget.isEditing
            ? (AppFeatures.aiCustomProviderOnly
                  ? l10n.customLyricsProcessingApi
                  : l10n.customApiProvider)
            : l10n.addCustomProvider,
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
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: l10n.providerLabel,
                        hintText: l10n.customProviderNameOptionalHint,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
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
                    const SizedBox(height: 12),
                    Theme(
                      data: Theme.of(context).copyWith(
                        dividerColor: Colors.transparent,
                      ),
                      child: ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        childrenPadding: const EdgeInsets.only(top: 8),
                        title: Text(
                          l10n.advancedSettings,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        children: [
                          DropdownButtonFormField<CustomAiProtocolOverride>(
                            initialValue: _protocolOverride,
                            decoration: InputDecoration(
                              labelText: l10n.apiProtocol,
                              border: const OutlineInputBorder(),
                            ),
                            items: [
                              DropdownMenuItem(
                                value: CustomAiProtocolOverride.auto,
                                child: Text(l10n.protocolAutoDetect),
                              ),
                              DropdownMenuItem(
                                value:
                                    CustomAiProtocolOverride.openAiCompatible,
                                child: Text(l10n.protocolOpenAiCompatible),
                              ),
                              DropdownMenuItem(
                                value: CustomAiProtocolOverride.googleAiStudio,
                                child: Text(l10n.protocolGeminiNative),
                              ),
                            ],
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() {
                                _protocolOverride = value;
                              });
                            },
                          ),
                          if (_protocolOverride !=
                              CustomAiProtocolOverride.googleAiStudio) ...[
                            const SizedBox(height: 12),
                            DropdownButtonFormField<CustomOpenAiAudioFormat>(
                              initialValue: _openAiAudioFormat,
                              decoration: InputDecoration(
                                labelText: l10n.openAiAudioFormat,
                                border: const OutlineInputBorder(),
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: CustomOpenAiAudioFormat.file,
                                  child: Text(l10n.openAiAudioFormatFile),
                                ),
                                DropdownMenuItem(
                                  value: CustomOpenAiAudioFormat.inputAudio,
                                  child: Text(l10n.openAiAudioFormatInputAudio),
                                ),
                              ],
                              onChanged: (value) {
                                if (value == null) return;
                                setState(() {
                                  _openAiAudioFormat = value;
                                });
                              },
                            ),
                          ],
                          if (_protocolOverride !=
                              CustomAiProtocolOverride.openAiCompatible) ...[
                            const SizedBox(height: 12),
                            DropdownButtonFormField<
                                CustomGeminiAudioUploadMode>(
                              initialValue: _geminiAudioUploadMode,
                              decoration: InputDecoration(
                                labelText: l10n.geminiAudioUploadMode,
                                border: const OutlineInputBorder(),
                              ),
                              items: [
                                DropdownMenuItem(
                                  value:
                                      CustomGeminiAudioUploadMode.inlineData,
                                  child: Text(l10n.geminiAudioUploadInline),
                                ),
                                DropdownMenuItem(
                                  value: CustomGeminiAudioUploadMode.filesApi,
                                  child: Text(l10n.geminiAudioUploadFilesApi),
                                ),
                              ],
                              onChanged: (value) {
                                if (value == null) return;
                                setState(() {
                                  _geminiAudioUploadMode = value;
                                });
                              },
                            ),
                          ],
                        ],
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
          onPressed: _isTesting
              ? null
              : () {
                  final baseUrl = _baseUrlController.text.trim();
                  final apiKey = _apiKeyController.text.trim();
                  if (baseUrl.isEmpty || apiKey.isEmpty) {
                    setState(() {
                      _statusText = l10n.enterBaseUrlAndApiKey;
                      _statusSuccess = false;
                    });
                    return;
                  }
                  Navigator.of(context).pop(
                    CustomProviderConfig(
                      baseUrl: baseUrl,
                      apiKey: apiKey,
                      name: _nameController.text.trim(),
                      protocolOverride: _protocolOverride,
                      openAiAudioFormat: _openAiAudioFormat,
                      geminiAudioUploadMode: _geminiAudioUploadMode,
                    ),
                  );
                },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
