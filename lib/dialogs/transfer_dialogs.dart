import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oktoast/oktoast.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:scoped_file_access/scoped_file_access.dart';
import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/sharing/sharing_service.dart';
import 'package:vynody/player/sharing/sharing_riverpod.dart';
import 'package:vynody/player/library/playlist_service.dart';
import 'package:vynody/utils/app_snack_bar.dart';
import 'package:vynody/utils/blur_constants.dart';
import 'package:vynody/utils/playlist_name.dart';
import 'package:vynody/l10n/app_localizations.dart';

import 'package:vynody/dialogs/metadata_sync_dialog.dart'
    show formatMetadataSyncBytes;
import 'package:vynody/utils/app_icons.dart';
void showIncomingTransferDialog(BuildContext context, IncomingTransferRequest request) {
  final theme = Theme.of(context);
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      final totalSize = request.files.fold<int>(0, (sum, f) => sum + f.size);
      final sizeMb = (totalSize / (1024 * 1024)).toStringAsFixed(1);
      
      String fileNames;
      if (request.files.length > 2) {
        fileNames = l10n.incomingFilesFormat(request.files[0].name, request.files[1].name, '${request.files.length}');
      } else {
        fileNames = request.files.map((f) => f.name).join(', ');
      }

      return AppBackdropFilter(
        filter: AppBlur.mediumFilter,
        child: Consumer(
          builder: (context, ref, _) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45)),
              ),
              title: Row(
                children: [
                  Icon(AppIcons.pick(AppIcons.share, Icons.share), color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.incomingTransferRequestTitle,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.incomingTransferFrom(request.senderName),
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.maxFinite,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fileNames,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.fileSizeMb(sizeMb),
                          style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.receiveFileHint,
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6), fontSize: 11),
                  ),
                ],
              ),
              actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              actions: [
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    request.onDecision(false);
                  },
                  child: Text(l10n.reject),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () async {
                    if (Platform.isAndroid) {
                      final settings = ref.read(settingsServiceProvider);
                      final sharingService = ref.read(sharingServiceProvider);
                      final currentPath = settings.lanSharingFolderPath.isNotEmpty
                          ? settings.lanSharingFolderPath
                          : sharingService.sharingFolderPath;

                      bool isInternal = false;
                      if (!settings.hasLanSharingFolderPath) {
                        isInternal = true;
                      } else {
                        try {
                          final docDir = await getApplicationDocumentsDirectory();
                          if (p.isWithin(docDir.path, currentPath) ||
                              p.equals(docDir.path, currentPath) ||
                              ScopedFileAccess.isAppPrivatePath(currentPath)) {
                            isInternal = true;
                          }
                        } catch (_) {}
                      }

                      if (isInternal) {
                        if (context.mounted) {
                          Navigator.of(context).pop();
                        }
                        request.onDecision(false);
                        showToast(l10n.receiveDirectoryNotSetWarning);
                        return;
                      }
                    }

                    if (context.mounted) {
                      Navigator.of(context).pop();
                    }
                    request.onDecision(true);
                  },
                  child: Text(l10n.accept, style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        ),
      );
    },
  );
}

void showIncomingMetadataSyncDialog(
  BuildContext context,
  IncomingMetadataSyncRequest request,
) {
  final theme = Theme.of(context);
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(dialogContext)!;
      final scopeLabels = request.scopes
          .map(
            (scope) => switch (scope) {
              LanMetadataScope.lyrics => l10n.metadataSyncScopeLyrics,
              LanMetadataScope.palettes => l10n.metadataSyncScopePalettes,
              LanMetadataScope.customArtwork => l10n.metadataSyncScopeArtwork,
              LanMetadataScope.videoCover => l10n.metadataSyncScopeVideoCover,
            },
          )
          .join(' · ');
      final message = l10n.incomingMetadataSyncFrom(
        request.senderName,
        request.summary.totalItems,
        formatMetadataSyncBytes(request.summary.totalBytes),
      );

      return AppBackdropFilter(
        filter: AppBlur.mediumFilter,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          title: Row(
            children: [
              Icon(
                AppIcons.pick(AppIcons.cloudUpload, Icons.sync_rounded),
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.incomingMetadataSyncTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message,
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                scopeLabels,
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          actions: [
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                request.onDecision(false);
              },
              child: Text(l10n.reject),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                request.onDecision(true);
              },
              child: Text(
                l10n.accept,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    },
  );
}

void showIncomingLyricsDialog(BuildContext context, IncomingLyricsRequest request) {
  final theme = Theme.of(context);
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      final title = l10n.incomingLyricsImportTitle;
      final message = l10n.incomingLyricsImportFrom(
        request.senderName,
        '${request.lyricsCount}',
      );

      return AppBackdropFilter(
        filter: AppBlur.mediumFilter,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          title: Row(
            children: [
              Icon(AppIcons.pick(AppIcons.lyrics, Icons.lyrics), color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message,
                style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 14),
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          actions: [
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                request.onDecision(false);
              },
              child: Text(l10n.reject),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                request.onDecision(true);
              },
              child: Text(l10n.accept, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    },
  );
}

void showIncomingPlaylistDialog(
  BuildContext context,
  IncomingPlaylistRequest request,
) {
  final theme = Theme.of(context);
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      final title = l10n.incomingPlaylistImportTitle;
      final message = l10n.incomingPlaylistImportFrom(
        request.senderName,
        request.playlistCount,
        request.songsCount,
      );

      return AppBackdropFilter(
        filter: AppBlur.mediumFilter,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          title: Row(
            children: [
              Icon(
                AppIcons.pick(AppIcons.playlist, Icons.playlist_play_rounded),
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message,
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          actions: [
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                request.onDecision(false);
              },
              child: Text(l10n.reject),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                request.onDecision(true);
              },
              child: Text(
                l10n.accept,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    },
  );
}

Future<List<Playlist>?> showSelectPlaylistsDialog(
  BuildContext context,
  List<Playlist> playlists,
) async {
  final l10n = AppLocalizations.of(context)!;
  final theme = Theme.of(context);
  final validPlaylists = playlists.where((p) => p.songs.isNotEmpty).toList();

  if (validPlaylists.isEmpty) {
    showToast(l10n.noPlaylistsAvailable);
    return null;
  }

  final selectedIds = <String>{...validPlaylists.map((p) => p.id)};

  return showModalBottomSheet<List<Playlist>>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          final isAllSelected = selectedIds.length == validPlaylists.length;

          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.7,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 16.0,
                  horizontal: 16.0,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.3,
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Row(
                      children: [
                        Icon(AppIcons.pick(AppIcons.playlist, Icons.playlist_play_rounded), size: 24),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.selectPlaylistsToSend,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              if (isAllSelected) {
                                selectedIds.clear();
                              } else {
                                selectedIds.addAll(
                                  validPlaylists.map((p) => p.id),
                                );
                              }
                            });
                          },
                          child: Text(
                            isAllSelected ? l10n.deselectAll : l10n.selectAll,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 1),
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: validPlaylists.length,
                        itemBuilder: (context, index) {
                          final playlist = validPlaylists[index];
                          final isSelected = selectedIds.contains(playlist.id);
                          final isFavorite =
                              playlist.id == PlaylistService.favoritePlaylistId;

                          return CheckboxListTile(
                            value: isSelected,
                            activeColor: theme.colorScheme.primary,
                            title: Text(
                              localizedPlaylistName(context, playlist),
                            ),
                            subtitle: Text(
                              l10n.songCount(playlist.songs.length),
                            ),
                            secondary: Icon(
                              isFavorite
                                  ? AppIcons.pick(AppIcons.favoriteActive, Icons.favorite_rounded)
                                  : AppIcons.pick(AppIcons.queue, Icons.queue_music),
                              color: isFavorite ? Colors.redAccent : null,
                            ),
                            onChanged: (val) {
                              setState(() {
                                if (val == true) {
                                  selectedIds.add(playlist.id);
                                } else {
                                  selectedIds.remove(playlist.id);
                                }
                              });
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(null),
                            child: Text(l10n.cancel),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: selectedIds.isEmpty
                                ? null
                                : () {
                                    final chosen = validPlaylists
                                        .where(
                                          (p) => selectedIds.contains(p.id),
                                        )
                                        .toList();
                                    Navigator.of(context).pop(chosen);
                                  },
                            child: Text(l10n.confirm),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

final Set<String> _shownDialogSessionIds = <String>{};

bool hasShownTransferProgressDialog(String sessionId) =>
    _shownDialogSessionIds.contains(sessionId);

void showTransferProgressDialog(BuildContext context, String sessionId) {
  if (_shownDialogSessionIds.contains(sessionId)) {
    return;
  }
  _shownDialogSessionIds.add(sessionId);

  final theme = Theme.of(context);
  showDialog(
    context: context,
    useRootNavigator: true,
    barrierDismissible: false,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      return AppBackdropFilter(
        filter: AppBlur.mediumFilter,
        child: Consumer(
          builder: (context, ref, child) {
            final sessions = ref.watch(activeTransfersProvider);
            final session = sessions.firstWhere(
              (s) => s.id == sessionId,
              orElse: () => TransferSession(
                id: sessionId,
                fileName: 'Unknown',
                totalBytes: 0,
                bytesTransferred: 0,
                isSending: false,
                deviceName: 'Device',
                status: TransferStatus.failed,
                filesCount: 0,
                completedFilesCount: 0,
              ),
            );

            // Auto close on completion/failure/cancellation
            if (session.status == TransferStatus.success ||
                session.status == TransferStatus.failed ||
                session.status == TransferStatus.cancelled) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                  
                  // Show quick status toast or SnackBar
                  final isSuccess = session.status == TransferStatus.success;
                  final isCancelled = session.status == TransferStatus.cancelled;
                  final direction = session.isSending ? l10n.sendDirection : l10n.receiveDirection;
                  final text = isSuccess
                      ? (session.isSending 
                          ? l10n.sendCompleted(session.fileName) 
                          : l10n.receiveCompleted(session.completedFilesCount ?? session.filesCount ?? 1))
                      : (isCancelled
                          ? (session.cancelReason != null && session.cancelReason!.isNotEmpty
                              ? l10n.transferCancelledWithReason(direction, session.cancelReason!)
                              : l10n.transferCancelled(direction))
                          : l10n.transferFailedFormat(direction, session.fileName));

                  
                  AppSnackBar.show(
                    context,
                    ref,
                    SnackBar(
                      content: Text(text),
                    ),
                  );
                }
              });
            }

            final speed = (session.bytesTransferred / (1024 * 1024)).toStringAsFixed(1);
            final total = (session.totalBytes / (1024 * 1024)).toStringAsFixed(1);
            final title = session.isSending ? l10n.sendingToDevice(session.deviceName) : l10n.receivingFromDevice(session.deviceName);

            final completedCount = session.completedFilesCount ?? 0;
            final filesCount = session.filesCount ?? 0;
            final activeCount = session.activeFiles.length;
            final hasMoreFiles = filesCount > (completedCount + activeCount);
            final double? containerHeight = hasMoreFiles ? 156 : null;

            return PopScope(
              canPop: session.status == TransferStatus.success ||
                  session.status == TransferStatus.failed ||
                  session.status == TransferStatus.cancelled,
              onPopInvokedWithResult: (didPop, result) {
                if (didPop) return;
              },
              child: AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45)),
                ),
                title: Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                content: AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  alignment: Alignment.topCenter,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.fileName,
                        style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 14),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      // 字节收完到入库完成之间有段空窗：不说明的话，进度条停在
                      // 100% 而曲库里搜不到新歌，像是传失败后被卡住了。
                      if (session.status == TransferStatus.indexing) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            SizedBox(
                              width: 12,
                              height: 12,
                              child: CircularProgressIndicator(
                                strokeWidth: 1.6,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n.lanSyncProgressIngesting,
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      LinearProgressIndicator(
                        value: session.progress,
                        backgroundColor: theme.colorScheme.surfaceContainerHighest,
                        color: theme.colorScheme.primary,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.progressFormat((session.progress * 100).toStringAsFixed(0)),
                            style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12),
                          ),
                          Text(
                            '$speed / $total MB',
                            style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12),
                          ),
                        ],
                      ),
                      if (session.activeFiles.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Divider(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
                        const SizedBox(height: 6),
                        Text(
                          l10n.currentlyTransferring,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: containerHeight,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 156),
                            child: SingleChildScrollView(
                              physics: const ClampingScrollPhysics(),
                              child: Column(
                                children: session.activeFiles.map((activeFile) {
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.all(10),
                                    width: double.maxFinite,
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: theme.colorScheme.outlineVariant.withValues(alpha: 0.2),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              AppIcons.pick(AppIcons.song, Icons.audiotrack_rounded),
                                              size: 14,
                                              color: theme.colorScheme.primary.withValues(alpha: 0.7),
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                activeFile.fileName,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              '${(activeFile.progress * 100).toStringAsFixed(0)}%',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: theme.colorScheme.primary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        LinearProgressIndicator(
                                          value: activeFile.progress,
                                          backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                          color: theme.colorScheme.primary.withValues(alpha: 0.7),
                                          minHeight: 4,
                                          borderRadius: BorderRadius.circular(2),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                actions: [
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      ref.read(sharingServiceProvider).cancelTransfer(sessionId);
                    },
                    child: Text(l10n.cancel),
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}

Future<String?> showConflictDialog(BuildContext context, String fileName) {
  final theme = Theme.of(context);
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      return AppBackdropFilter(
        filter: AppBlur.mediumFilter,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          title: Row(
            children: [
              Icon(AppIcons.pick(AppIcons.warning, Icons.warning_amber_rounded), color: theme.colorScheme.error),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.fileConflictTitle,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.fileConflictMessage,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(
                fileName,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.fileConflictChooseAction,
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12),
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          actions: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop('skip'),
                      child: Text(l10n.skipAction),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop('overwrite'),
                      child: Text(l10n.overwriteAction),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop('skip_all'),
                      child: Text(l10n.skipAllAction),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop('overwrite_all'),
                      child: Text(l10n.overwriteAllAction),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}
