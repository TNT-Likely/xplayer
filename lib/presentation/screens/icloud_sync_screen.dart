import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xplayer/localization/app_localizations.dart';
import 'package:xplayer/presentation/screens/lan_sync_preview_screen.dart';
import 'package:xplayer/presentation/screens/pro_membership.dart';
import 'package:xplayer/services/sync/icloud_sync_controller.dart';
import 'package:xplayer/shared/theme/app_tokens.dart';
import 'package:xplayer/utils/toast.dart';
import 'package:xplayer_storekit/xplayer_storekit.dart';

class IcloudSyncScreen extends StatefulWidget {
  const IcloudSyncScreen({super.key});

  @override
  State<IcloudSyncScreen> createState() => _IcloudSyncScreenState();
}

class _IcloudSyncScreenState extends State<IcloudSyncScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(context.read<IcloudSyncController>().refreshStatus());
      }
    });
  }

  String _formatTimestamp(int epochMs) {
    if (epochMs <= 0) return '—';
    final dt = DateTime.fromMillisecondsSinceEpoch(epochMs).toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}';
  }

  void _showError(String? code, AppLocalizations l) {
    if (!mounted) return;
    final msg = switch (code) {
      'no_account' => l.icloudNoAccount,
      'payload_too_large' => l.icloudPayloadTooLarge,
      'empty_cloud' => l.icloudNoSnapshot,
      _ => l.icloudSyncError,
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _handleUpload(IcloudSyncController icloud) async {
    if (!await ensureProAccess(context) || !mounted) return;
    final l = AppLocalizations.of(context)!;
    final status = await icloud.uploadNow();
    if (!mounted) return;
    if (status == 'uploaded') {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.icloudUploadSuccess)));
    } else {
      _showError(status, l);
    }
  }

  Future<void> _handleRestoreAll(IcloudSyncController icloud) async {
    if (!await ensureProAccess(context) || !mounted) return;
    final l = AppLocalizations.of(context)!;
    final res = await icloud.restoreAll();
    if (!mounted) return;
    if (res != null) {
      showToast(
        l.syncResult(
          res.playlistsAdded,
          res.favoritesAdded,
          res.settingsApplied,
        ),
      );
    } else {
      _showError(icloud.errorCode, l);
    }
  }

  Future<void> _handleSelectiveRestore(IcloudSyncController icloud) async {
    if (!await ensureProAccess(context) || !mounted) return;
    final l = AppLocalizations.of(context)!;
    try {
      final bundle = await icloud.pullBundle();
      if (!mounted) return;
      if (bundle == null) {
        _showError('empty_cloud', l);
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => LanSyncPreviewScreen(
            bundle: bundle,
            requireFullPro: true,
            onApplied: () =>
                icloud.markRemoteApplied(icloud.cloudMeta?.updatedAt),
          ),
        ),
      );
    } catch (_) {
      if (mounted) _showError('sync_error', l);
    }
  }

  Future<void> _handleToggleAutoSync(
    IcloudSyncController icloud,
    bool next,
  ) async {
    if (next) {
      if (!await ensureProAccess(context) || !mounted) return;
    }
    await icloud.setAutoSync(next);
  }

  Future<void> _handleClearCloud(IcloudSyncController icloud) async {
    final l = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.icloudClearBackup),
        content: Text(l.icloudClearConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final status = await icloud.clearCloud();
    if (!mounted) return;
    if (status == 'cleared') {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.icloudClearedSuccess)));
    } else {
      _showError(status, l);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final store = context.watch<ProMembership>();
    final icloud = context.watch<IcloudSyncController>();
    final meta = icloud.cloudMeta;
    final canOperate = icloud.ready && icloud.signedIn && !icloud.busy;

    return Theme(
      data: guideTheme(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.icloudSync),
          actions: [
            IconButton(
              tooltip: l.proRetry,
              onPressed: icloud.busy ? null : () => icloud.refreshStatus(),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.icloudSyncSubtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      color: Colors.white70,
                    ),
                  ),
                  if (icloud.simulator) ...[
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xff193b2e),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          l.icloudSimulatorBadge,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTokens.brand,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (icloud.busy) const LinearProgressIndicator(),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xff1d2321),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              icloud.signedIn
                                  ? Icons.cloud_done_outlined
                                  : Icons.cloud_off_outlined,
                              color: icloud.signedIn
                                  ? AppTokens.brand
                                  : Colors.white54,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l.icloudCloudCardTitle,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (!icloud.ready)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: LinearProgressIndicator(),
                          )
                        else if (!icloud.signedIn) ...[
                          Text(
                            l.icloudNoAccount,
                            style: const TextStyle(
                              color: Colors.white70,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: icloud.busy
                                ? null
                                : () => icloud.refreshStatus(),
                            icon: const Icon(Icons.refresh, size: 18),
                            label: Text(l.proRetry),
                          ),
                        ] else if (meta == null)
                          Text(
                            l.icloudNoSnapshot,
                            style: const TextStyle(color: Colors.white60),
                          )
                        else ...[
                          Text(
                            l.icloudSnapshotFrom(
                              meta.deviceName,
                              _formatTimestamp(meta.updatedAt),
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l.icloudSnapshotCounts(
                              meta.playlistsCount,
                              meta.favoritesCount,
                              meta.followedCount,
                            ),
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xff1d2321),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: SwitchListTile(
                      value: store.canUsePro && icloud.autoSync,
                      onChanged: icloud.busy
                          ? null
                          : (v) => _handleToggleAutoSync(icloud, v),
                      title: Row(
                        children: [
                          Flexible(child: Text(l.icloudAutoSync)),
                          if (!store.canUsePro) ...[
                            const SizedBox(width: 8),
                            buildProPill(),
                          ],
                        ],
                      ),
                      subtitle: Text(
                        l.icloudAutoSyncHint,
                        style: const TextStyle(color: Colors.white60),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xff1d2321),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.icloudLocalSection,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l.icloudSnapshotCounts(
                            icloud.localPlaylistsCount,
                            icloud.localFavoritesCount,
                            icloud.localFollowedCount,
                          ),
                          style: const TextStyle(color: Colors.white70),
                        ),
                        if (icloud.localSkippedFilePlaylists > 0) ...[
                          const SizedBox(height: 6),
                          Text(
                            l.icloudLocalFileSkipped(
                              icloud.localSkippedFilePlaylists,
                            ),
                            style: const TextStyle(
                              color: Colors.amberAccent,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: canOperate ? () => _handleUpload(icloud) : null,
                    icon: const Icon(Icons.cloud_upload_outlined),
                    label: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l.icloudUploadNow),
                          if (!store.canUsePro) ...[
                            const SizedBox(width: 8),
                            buildProPill(onFilled: true),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (icloud.signedIn && meta != null) ...[
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: canOperate
                          ? () => _handleRestoreAll(icloud)
                          : null,
                      icon: const Icon(Icons.cloud_download_outlined),
                      label: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(l.icloudRestoreAll),
                            if (!store.canUsePro) ...[
                              const SizedBox(width: 8),
                              buildProPill(),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: canOperate
                          ? () => _handleSelectiveRestore(icloud)
                          : null,
                      icon: const Icon(Icons.checklist_rtl, size: 18),
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l.icloudRestoreSelective),
                          if (!store.canUsePro) ...[
                            const SizedBox(width: 6),
                            buildProPill(),
                          ],
                        ],
                      ),
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: TextButton(
                        onPressed: canOperate
                            ? () => _handleClearCloud(icloud)
                            : null,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                        ),
                        child: Text(l.icloudClearBackup),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
