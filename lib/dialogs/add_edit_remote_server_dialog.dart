import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oktoast/oktoast.dart';
import 'package:vynody/l10n/app_localizations.dart';
import 'package:vynody/player/remote/remote_server_models.dart';
import 'package:vynody/player/remote/remote_server_riverpod.dart';
import 'package:vynody/dialogs/upgrade_to_pro_dialog.dart';
import 'package:vynody/player/pro/pro_license_service.dart';
import 'package:vynody/player/pro/pro_models.dart';
import 'package:vynody/utils/app_surface_palette.dart';
import '../widgets/app_bottom_sheet.dart';

import 'package:vynody/utils/app_icons.dart';
class AddEditRemoteServerDialog extends ConsumerStatefulWidget {
  final RemoteServer? server;

  const AddEditRemoteServerDialog({super.key, this.server});

  static Future<bool?> show(
    BuildContext context, {
    RemoteServer? server,
    WidgetRef? ref,
  }) async {
    final container =
        ref != null ? null : ProviderScope.containerOf(context, listen: false);
    final isUnlocked = ref != null
        ? ref.read(isProUnlockedProvider)
        : (container?.read(isProUnlockedProvider) ?? false);
    if (!isUnlocked) {
      if (context.mounted) {
        await showUpgradeToProDialog(
          context,
          initialFeature: ProFeature.cloudLibrary,
        );
      }
      return false;
    }

    return showAppAdaptiveModal<bool>(
      context: context,
      useRootNavigator: true,
      builder: (context) => AddEditRemoteServerDialog(server: server),
    );
  }

  @override
  ConsumerState<AddEditRemoteServerDialog> createState() =>
      _AddEditRemoteServerDialogState();
}

class _AddEditRemoteServerDialogState
    extends ConsumerState<AddEditRemoteServerDialog> {
  final _formKey = GlobalKey<FormState>();
  late RemoteServerType _serverType;
  late final TextEditingController _nameController;
  late final TextEditingController _urlController;
  late final TextEditingController _usernameController;
  late final TextEditingController _passwordController;
  late final TextEditingController _customPathController;
  late final TextEditingController _domainController;
  int? _maxBitRate;
  bool _ignoreSsl = false;
  bool _obscurePassword = true;

  bool _isTesting = false;
  bool _isSaving = false;
  ConnectionTestResult? _testResult;
  RemoteServerType? _mismatchedServerType;
  String? _lastVerifiedUrl;
  RemoteServerType? _lastVerifiedType;

  bool get _isEditing => widget.server != null;

  @override
  void initState() {
    super.initState();
    final s = widget.server;
    _serverType = s?.type ?? RemoteServerType.subsonic;
    _nameController = TextEditingController(text: s?.name ?? '');
    _urlController = TextEditingController(text: s?.url ?? '')
      ..addListener(_handleUrlChanged);
    _usernameController = TextEditingController(text: s?.username ?? '');
    _passwordController = TextEditingController();
    _customPathController = TextEditingController(text: s?.customPath ?? '');
    _domainController = TextEditingController(text: s?.domain ?? '');
    _maxBitRate = s?.maxBitRate;
    _ignoreSsl = s?.ignoreSsl ?? false;

    _passwordController.addListener(_onPasswordChanged);
    if (_isEditing) {
      _loadExistingPassword(s!.id);
    } else {
      _passwordLoaded = true;
    }
  }

  void _onPasswordChanged() {
    _passwordDirty = true;
  }

  bool _passwordLoaded = false;
  bool _passwordDirty = false;

  Future<void> _loadExistingPassword(String serverId) async {
    final pwd = await ref.read(remoteServersProvider.notifier).getPassword(serverId);
    if (!mounted) return;
    _passwordLoaded = true;
    if (!_passwordDirty && pwd != null) {
      _passwordController.text = pwd;
    }
  }

  void _handleUrlChanged() {
    final text = _urlController.text.trim().toLowerCase();
    if (!_isEditing && text.isNotEmpty) {
      if (text.startsWith('smb://') || text.contains(':445')) {
        if (_serverType != RemoteServerType.smb) {
          setState(() {
            _serverType = RemoteServerType.smb;
          });
        }
      } else if (text.contains('/emby')) {
        if (_serverType != RemoteServerType.emby) {
          setState(() {
            _serverType = RemoteServerType.emby;
          });
        }
      } else if ((text.contains(':8096') && _serverType != RemoteServerType.emby) ||
          text.contains('/jellyfin')) {
        if (_serverType != RemoteServerType.jellyfin) {
          setState(() {
            _serverType = RemoteServerType.jellyfin;
          });
        }
      } else if (text.contains('/dav') || text.contains('/remote.php/webdav')) {
        if (_serverType != RemoteServerType.webdav) {
          setState(() {
            _serverType = RemoteServerType.webdav;
          });
        }
      } else if (text.contains(':4533') || text.contains('/subsonic') || text.contains('/rest')) {
        if (_serverType != RemoteServerType.subsonic) {
          setState(() {
            _serverType = RemoteServerType.subsonic;
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _urlController.removeListener(_handleUrlChanged);
    _passwordController.removeListener(_onPasswordChanged);
    _nameController.dispose();
    _urlController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _customPathController.dispose();
    _domainController.dispose();
    super.dispose();
  }

  String _resolveServerName([String? inputName]) {
    final rawInput = (inputName ?? _nameController.text).trim();
    final defaultBaseName = switch (_serverType) {
      RemoteServerType.subsonic => 'Navidrome',
      RemoteServerType.jellyfin => 'Jellyfin',
      RemoteServerType.emby => 'Emby',
      RemoteServerType.webdav => 'WebDAV',
      RemoteServerType.smb => 'Samba (SMB)',
    };

    final existingServers = ref.read(remoteServersProvider).asData?.value ?? [];
    final currentId = widget.server?.id;
    final otherNames = existingServers
        .where((s) => s.id != currentId)
        .map((s) => s.name.trim().toLowerCase())
        .toSet();

    if (rawInput.isNotEmpty) {
      return rawInput;
    }

    if (!otherNames.contains(defaultBaseName.toLowerCase())) {
      return defaultBaseName;
    }

    int index = 2;
    while (otherNames.contains('$defaultBaseName ($index)'.toLowerCase())) {
      index++;
    }
    return '$defaultBaseName ($index)';
  }

  RemoteServer _buildServerModel() {
    return RemoteServer(
      id: widget.server?.id ??
          'srv_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}',
      name: _resolveServerName(),
      type: _serverType,
      url: _urlController.text.trim(),
      username: _usernameController.text.trim(),
      customPath: _serverType == RemoteServerType.webdav ||
              _serverType == RemoteServerType.smb
          ? _customPathController.text.trim().isNotEmpty
              ? _customPathController.text.trim()
              : null
          : null,
      domain: _serverType == RemoteServerType.smb &&
              _domainController.text.trim().isNotEmpty
          ? _domainController.text.trim()
          : null,
      maxBitRate: _serverType.isMediaLibrary ? _maxBitRate : null,
      ignoreSsl: _ignoreSsl,
      createdAt: widget.server?.createdAt ?? DateTime.now(),
      lastConnectedAt: widget.server?.lastConnectedAt,
    );
  }

  Future<void> _runTestConnection() async {
    if (_urlController.text.trim().isEmpty) {
      showToast('Please enter server URL first');
      return;
    }

    setState(() {
      _isTesting = true;
      _testResult = null;
      _mismatchedServerType = null;
    });

    try {
      final tempServer = _buildServerModel();
      final result = await ref.read(remoteServersProvider.notifier).testConnection(
            tempServer,
            _passwordController.text,
          );

      if (mounted) {
        if (result.isSuccess &&
            result.detectedCustomPath != null &&
            _serverType == RemoteServerType.webdav &&
            _customPathController.text.trim().isEmpty) {
          _customPathController.text = result.detectedCustomPath!;
        }
        setState(() {
          _testResult = result;
          _mismatchedServerType = result.detectedServerType;
          _lastVerifiedUrl = tempServer.url;
          _lastVerifiedType = tempServer.type;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _testResult = ConnectionTestResult.failure(e.toString());
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isTesting = false;
        });
      }
    }
  }

  Future<void> _saveServer() async {
    if (_isSaving || _isTesting || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
      _mismatchedServerType = null;
    });

    var saved = false;
    try {
      final server = _buildServerModel();
      if (_serverType.isJellyfinFamily &&
          (_lastVerifiedUrl != server.url || _lastVerifiedType != _serverType)) {
        final detectedType = await ref
            .read(remoteServersProvider.notifier)
            .detectMismatchedServerType(server);

        if (!mounted) return;

        _lastVerifiedUrl = server.url;
        _lastVerifiedType = _serverType;

        if (detectedType != null && detectedType != _serverType) {
          setState(() {
            _mismatchedServerType = detectedType;
          });
          return;
        }
      }

      final pwd = _passwordController.text;

      if (_isEditing) {
        // 仅在旧密码已加载完成或用户手动修改过密码时才允许显式传入空串清空凭据。
        final shouldUpdatePwd = _passwordLoaded || _passwordDirty;
        await ref.read(remoteServersProvider.notifier).updateServer(
              server,
              newPassword: shouldUpdatePwd ? pwd : null,
            );
      } else {
        await ref.read(remoteServersProvider.notifier).addServer(server, pwd);
      }

      saved = true;
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        showToast(e.toString());
      }
    } finally {
      if (mounted && !saved) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  IconData _getServerIcon(RemoteServerType type) {
    return switch (type) {
      RemoteServerType.subsonic => AppIcons.pick(AppIcons.libraryHomeActive, Icons.library_music_rounded),
      RemoteServerType.jellyfin => AppIcons.pick(AppIcons.server, Icons.movie_filter_outlined),
      RemoteServerType.emby => AppIcons.pick(AppIcons.playCircle, Icons.play_circle_outline_rounded),
      RemoteServerType.webdav => AppIcons.pick(AppIcons.folder, Icons.folder_copy_outlined),
      RemoteServerType.smb => AppIcons.pick(AppIcons.server, Icons.dns_outlined),
    };
  }

  DropdownMenuItem<RemoteServerType> _buildServerTypeSectionHeader(
    String title,
    ThemeData theme, {
    bool showTopDivider = false,
  }) {
    return DropdownMenuItem<RemoteServerType>(
      enabled: false,
      value: null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showTopDivider) const Divider(height: 12, thickness: 0.5),
          Padding(
            padding: EdgeInsets.fromLTRB(4, showTopDivider ? 2 : 4, 4, 4),
            child: Text(
              title,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServerTypeRow(RemoteServerType type) {
    return Row(
      children: [
        Icon(_getServerIcon(type), size: 20),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            type.displayName,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  List<DropdownMenuItem<RemoteServerType>> _buildServerTypeItems(
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    final libraryTypes = RemoteServerType.values.where((t) => t.isMediaLibrary);
    final directoryTypes =
        RemoteServerType.values.where((t) => !t.isMediaLibrary);

    return [
      _buildServerTypeSectionHeader(l10n.serverTypeMediaLibrary, theme),
      for (final type in libraryTypes)
        DropdownMenuItem<RemoteServerType>(
          value: type,
          child: SizedBox(height: 44, child: _buildServerTypeRow(type)),
        ),
      _buildServerTypeSectionHeader(
        l10n.serverTypeRemoteDirectory,
        theme,
        showTopDivider: true,
      ),
      for (final type in directoryTypes)
        DropdownMenuItem<RemoteServerType>(
          value: type,
          child: SizedBox(height: 44, child: _buildServerTypeRow(type)),
        ),
    ];
  }

  List<Widget> _buildSelectedServerTypeItems() {
    final libraryTypes = RemoteServerType.values.where((t) => t.isMediaLibrary);
    final directoryTypes =
        RemoteServerType.values.where((t) => !t.isMediaLibrary);

    return [
      const SizedBox.shrink(),
      for (final type in libraryTypes) _buildServerTypeRow(type),
      const SizedBox.shrink(),
      for (final type in directoryTypes) _buildServerTypeRow(type),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return AppAdaptiveSheet(
      dialogMaxWidth: 600,
      sheetMaxWidth: 680,
      landscapeMaxWidth: 860,
      dialogHeight: 680,
      expandHeight: true,
      padding: EdgeInsets.fromLTRB(24, 8, 24, max(16.0, bottomInset + 16.0)),
      titleWidget: Row(
        children: [
          Icon(
            _getServerIcon(_serverType),
            color: theme.colorScheme.primary,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _isEditing ? l10n.editRemoteServer : l10n.addRemoteServer,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<RemoteServerType>(
                      initialValue: _serverType,
                      isExpanded: true,
                      itemHeight: null,
                      dropdownColor: AppSurfacePalette.elevatedSurface(
                        theme.colorScheme,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      decoration: InputDecoration(
                        labelText: l10n.serverType,
                        prefixIcon: Icon(_getServerIcon(_serverType)),
                        border: const OutlineInputBorder(),
                      ),
                      selectedItemBuilder: (_) =>
                          _buildSelectedServerTypeItems(),
                      items: _buildServerTypeItems(l10n, theme),
                      onChanged: (val) {
                        if (val != null && val != _serverType) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) {
                              setState(() {
                                _serverType = val;
                                _testResult = null;
                              });
                            }
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: l10n.serverName,
                            hintText: _resolveServerName(''),
                            prefixIcon: Icon(AppIcons.pick(AppIcons.artist, Icons.badge_outlined)),
                            border: const OutlineInputBorder(),
                          ),
                          validator: (val) {
                            final input = val?.trim() ?? '';
                            if (input.isNotEmpty) {
                              final existingServers =
                                  ref.read(remoteServersProvider).asData?.value ?? [];
                              final hasDuplicate = existingServers.any(
                                (s) =>
                                    s.id != widget.server?.id &&
                                    s.name.trim().toLowerCase() ==
                                        input.toLowerCase(),
                              );
                              if (hasDuplicate) {
                                return l10n.serverNameAlreadyExists;
                              }
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _urlController,
                          decoration: InputDecoration(
                            labelText: l10n.serverUrl,
                            hintText: switch (_serverType) {
                              RemoteServerType.subsonic => 'http://192.168.1.100:4533',
                              RemoteServerType.jellyfin => 'http://192.168.1.100:8096',
                              RemoteServerType.emby => 'http://192.168.1.100:8096',
                              RemoteServerType.webdav => 'https://dav.example.com/remote.php/webdav',
                              RemoteServerType.smb => '192.168.1.100 or 192.168.1.100:445',
                            },
                            prefixIcon: Icon(AppIcons.pick(AppIcons.link, Icons.link_rounded)),
                            border: const OutlineInputBorder(),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Server URL is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isNarrow = constraints.maxWidth < 360;
                            final usernameField = TextFormField(
                              controller: _usernameController,
                              decoration: InputDecoration(
                                labelText: l10n.serverUsername,
                                prefixIcon: Icon(AppIcons.pick(AppIcons.artist, Icons.person_outline)),
                                border: const OutlineInputBorder(),
                              ),
                            );
                            final passwordField = TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: l10n.serverPassword,
                                prefixIcon: Icon(AppIcons.pick(AppIcons.lock, Icons.lock_outline)),
                                suffixIcon: IconButton(
                                  icon: Icon(_obscurePassword
                                      ? AppIcons.pick(AppIcons.eyeSlash, Icons.visibility_off)
                                      : AppIcons.pick(AppIcons.eye, Icons.visibility)),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                                border: const OutlineInputBorder(),
                              ),
                            );

                            if (isNarrow) {
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  usernameField,
                                  const SizedBox(height: 14),
                                  passwordField,
                                ],
                              );
                            }

                            return Row(
                              children: [
                                Expanded(child: usernameField),
                                const SizedBox(width: 12),
                                Expanded(child: passwordField),
                              ],
                            );
                          },
                        ),
                        if (_serverType == RemoteServerType.webdav) ...[
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _customPathController,
                            decoration: InputDecoration(
                              labelText: l10n.customPath,
                              hintText: '/Music',
                              prefixIcon: Icon(AppIcons.pick(AppIcons.folderOpen, Icons.folder_open_outlined)),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ],
                        if (_serverType == RemoteServerType.smb) ...[
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _customPathController,
                            decoration: InputDecoration(
                              labelText: l10n.smbShareLabel,
                              hintText: l10n.smbShareHint,
                              prefixIcon: Icon(AppIcons.pick(AppIcons.folder, Icons.folder_shared_outlined)),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _domainController,
                            decoration: InputDecoration(
                              labelText: l10n.smbDomainLabel,
                              hintText: 'WORKGROUP',
                              prefixIcon: Icon(AppIcons.pick(AppIcons.globe, Icons.domain_outlined)),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ],
                        if (_serverType.isMediaLibrary) ...[
                          const SizedBox(height: 14),
                          DropdownButtonFormField<int?>(
                            initialValue: _maxBitRate,
                            isExpanded: true,
                            dropdownColor: AppSurfacePalette.elevatedSurface(
                              theme.colorScheme,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            decoration: InputDecoration(
                              labelText: l10n.maxBitRate,
                              prefixIcon: Icon(AppIcons.pick(AppIcons.waveform, Icons.graphic_eq_rounded)),
                              border: const OutlineInputBorder(),
                            ),
                            items: [
                              DropdownMenuItem(
                                value: null,
                                child: Text(
                                  l10n.transcodeBitrateRaw,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              DropdownMenuItem(
                                value: 320,
                                child: Text(
                                  l10n.transcodeBitrate320,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              DropdownMenuItem(
                                value: 192,
                                child: Text(
                                  l10n.transcodeBitrate192,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              DropdownMenuItem(
                                value: 128,
                                child: Text(
                                  l10n.transcodeBitrate128,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                            onChanged: (val) {
                              setState(() {
                                _maxBitRate = val;
                              });
                            },
                          ),
                        ],
                        if (_serverType != RemoteServerType.smb) ...[
                          const SizedBox(height: 10),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.ignoreSsl),
                            subtitle: Text(l10n.ignoreSslDescription),
                            value: _ignoreSsl,
                            onChanged: (val) {
                              setState(() {
                                _ignoreSsl = val;
                              });
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (_testResult != null) ...[
                  const SizedBox(height: 12),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _testResult!.isSuccess
                            ? Colors.green.withValues(alpha: 0.12)
                            : Colors.red.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _testResult!.isSuccess
                              ? Colors.green.withValues(alpha: 0.4)
                              : Colors.red.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            _testResult!.isSuccess
                                ? AppIcons.pick(AppIcons.checkCircle, Icons.check_circle_outline)
                                : AppIcons.pick(AppIcons.warning, Icons.error_outline),
                            color: _testResult!.isSuccess
                                ? Colors.green
                                : Colors.red,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxHeight: 180),
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _testResult!.isSuccess
                                          ? '${l10n.connectionSuccess} (${_testResult!.serverVersion ?? ""})'
                                          : l10n.connectionFailed,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: _testResult!.isSuccess
                                            ? Colors.green
                                            : Colors.red,
                                      ),
                                    ),
                                    if (_testResult!.songCount != null)
                                      Text(
                                        l10n.songsFoundCount(_testResult!.songCount!),
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    if (_testResult!.isSuccess &&
                                        _testResult!.detectedCustomPath != null)
                                      Text(
                                        l10n.autoDetectedPath(_testResult!.detectedCustomPath!),
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.green.shade800,
                                        ),
                                      ),
                                    if (_testResult!.isSuccess &&
                                        _testResult!.availableShares != null &&
                                        _testResult!.availableShares!.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        l10n.detectedSharesHint,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: theme.colorScheme.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: _testResult!.availableShares!
                                            .map((share) {
                                          final isSelected =
                                              _customPathController.text
                                                      .trim() ==
                                                  share;
                                          return ActionChip(
                                            avatar: Icon(
                                                AppIcons.pick(AppIcons.folder, Icons.folder_shared),
                                                size: 14),
                                            label: Text(share),
                                            backgroundColor: isSelected
                                                ? theme.colorScheme
                                                    .primaryContainer
                                                : null,
                                            onPressed: () {
                                              setState(() {
                                                _customPathController.text =
                                                    share;
                                              });
                                            },
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                    if (!_testResult!.isSuccess &&
                                        _testResult!.message.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        _testResult!.message,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: theme
                                              .colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              setState(() {
                                _testResult = null;
                              });
                            },
                            child: Icon(
                              AppIcons.pick(AppIcons.close, Icons.close),
                              size: 16,
                              color: theme.colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (_mismatchedServerType != null &&
                    _mismatchedServerType != _serverType) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.red.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          AppIcons.pick(AppIcons.warning, Icons.warning_amber_rounded),
                          color: Colors.red,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.serverTypeMismatchWarning(
                                  _mismatchedServerType!.displayName,
                                  _serverType.displayName,
                                ),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.red,
                                ),
                              ),
                              const SizedBox(height: 6),
                              OutlinedButton.icon(
                                onPressed: () {
                                  final targetType = _mismatchedServerType!;
                                  setState(() {
                                    _serverType = targetType;
                                    _mismatchedServerType = null;
                                    _lastVerifiedUrl =
                                        _urlController.text.trim();
                                    _lastVerifiedType = targetType;
                                  });
                                },
                                icon: Icon(
                                  AppIcons.pick(AppIcons.swap, Icons.swap_horiz_rounded),
                                  size: 16,
                                ),
                                label: Text(
                                  l10n.switchToServerType(
                                    _mismatchedServerType!.displayName,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red,
                                  side: BorderSide(
                                    color: Colors.red.withValues(alpha: 0.5),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  textStyle: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            setState(() {
                              _mismatchedServerType = null;
                            });
                          },
                          child: Icon(
                            AppIcons.pick(AppIcons.close, Icons.close),
                            size: 16,
                            color: theme.colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 360;
                    final testButton = OutlinedButton.icon(
                      onPressed:
                          (_isTesting || _isSaving) ? null : _runTestConnection,
                      icon: _isTesting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(AppIcons.pick(AppIcons.gauge, Icons.network_ping_rounded)),
                      label: Text(
                        _isTesting
                            ? l10n.testingConnection
                            : l10n.testConnection,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                    final actionButtons = Row(
                      mainAxisSize: isNarrow ? MainAxisSize.max : MainAxisSize.min,
                      mainAxisAlignment: isNarrow ? MainAxisAlignment.end : MainAxisAlignment.start,
                      children: [
                        TextButton(
                          onPressed: _isSaving
                              ? null
                              : () => Navigator.of(context).pop(false),
                          child: Text(l10n.cancel),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: (_isSaving || _isTesting) ? null : _saveServer,
                          child: _isSaving
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(l10n.save),
                        ),
                      ],
                    );

                    if (isNarrow) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          testButton,
                          const SizedBox(height: 10),
                          actionButtons,
                        ],
                      );
                    }

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(child: testButton),
                        const SizedBox(width: 8),
                        actionButtons,
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      }
    }
