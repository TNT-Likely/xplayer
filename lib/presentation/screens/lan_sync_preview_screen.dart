import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xplayer/localization/app_localizations.dart';
import 'package:xplayer/presentation/screens/pro_membership.dart';
import 'package:xplayer/providers/locale_provider.dart';
import 'package:xplayer/providers/media_provider.dart';
import 'package:xplayer/services/sync/config_bundle.dart';
import 'package:xplayer/services/sync/config_import_service.dart';
import 'package:xplayer/services/sync/icloud_sync_controller.dart';
import 'package:xplayer/services/sync/sync_selection.dart';
import 'package:xplayer/utils/toast.dart';
import 'package:xplayer_storekit/xplayer_storekit.dart';

/// 预览拉取到的配置(局域网或 iCloud),逐项勾选后应用到本机。
class LanSyncPreviewScreen extends StatefulWidget {
  final ConfigBundle bundle;
  final bool requireFullPro;
  final Future<void> Function()? onApplied;

  const LanSyncPreviewScreen({
    super.key,
    required this.bundle,
    this.requireFullPro = false,
    this.onApplied,
  });

  @override
  State<LanSyncPreviewScreen> createState() => _LanSyncPreviewScreenState();
}

class _LanSyncPreviewScreenState extends State<LanSyncPreviewScreen> {
  late final Set<String> _playlistUrls;
  late bool _proxy;
  late final Set<String> _favoriteIds;
  late final Set<String> _settingKeys;
  late final Set<String> _followedTitles;
  bool _applying = false;

  @override
  void initState() {
    super.initState();
    final b = widget.bundle;
    _playlistUrls = b.playlists
        .where((p) => !isLocalFilePlaylistUrl(p.url))
        .map((p) => p.url)
        .toSet();
    _proxy = b.proxy != null;
    _favoriteIds = b.favorites
        .map((f) => f['id'])
        .whereType<String>()
        .toSet();
    _settingKeys = b.settings.keys.toSet();
    _followedTitles = b.followedTitles.toSet();
  }

  Future<void> _apply() async {
    final l = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);
    MediaProvider? mediaProvider;
    LocaleProvider? localeProvider;
    IcloudSyncController? icloudController;
    try {
      mediaProvider = context.read<MediaProvider>();
      localeProvider = context.read<LocaleProvider>();
      icloudController = context.read<IcloudSyncController>();
    } catch (_) {}

    final bool allowed;
    if (widget.requireFullPro) {
      allowed = await ensureProAccess(context);
    } else {
      allowed = await ensureLanProAccess(context);
    }
    if (!allowed || !mounted) return;

    setState(() => _applying = true);
    try {
      final res = await ConfigImportService().import(
        widget.bundle,
        SyncSelection(
          playlistUrls: _playlistUrls,
          proxy: _proxy,
          favoriteIds: _favoriteIds,
          settingKeys: _settingKeys,
          followedTitles: _followedTitles,
        ),
      );
      if (mounted) {
        await reloadImportedAppState(
          mediaProvider: mediaProvider,
          localeProvider: localeProvider,
        );
        if (widget.onApplied != null) {
          await widget.onApplied!();
        } else {
          icloudController?.scheduleAutoUpload();
        }
        if (!mounted) return;
        showToast(
          l.syncResult(
            res.playlistsAdded,
            res.favoritesAdded,
            res.settingsApplied,
          ),
        );
        navigator.pop(true);
      }
    } catch (e) {
      if (mounted) showToast('${l.syncFailed}: $e');
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  Widget _section(String title, List<Widget> children) {
    if (children.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.greenAccent,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ...children,
      ],
    );
  }

  CheckboxListTile _check(
    String title,
    String? subtitle,
    bool value,
    ValueChanged<bool?> onChanged,
  ) {
    return CheckboxListTile(
      dense: true,
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: Colors.greenAccent,
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: subtitle == null
          ? null
          : Text(subtitle, style: const TextStyle(color: Colors.white54)),
      value: value,
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final store = context.watch<ProMembership>();
    final unlocked = widget.requireFullPro
        ? store.canUsePro
        : store.canUseLanPro;
    final b = widget.bundle;
    final syncablePlaylists = b.playlists
        .where((p) => !isLocalFilePlaylistUrl(p.url))
        .toList();

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 18, 18, 18),
      appBar: AppBar(
        title: Text(
          '${l.syncPreviewTitle} · ${b.deviceName}',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        children: [
          if (b.localPlaylistsSkipped > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(
                l.icloudLocalFileSkipped(b.localPlaylistsSkipped),
                style: const TextStyle(color: Colors.white54, fontSize: 12.5),
              ),
            ),
          _section(l.syncSecPlaylists, [
            for (final p in syncablePlaylists)
              _check(p.name, p.url, _playlistUrls.contains(p.url), (v) {
                setState(() {
                  if (v == true) {
                    _playlistUrls.add(p.url);
                  } else {
                    _playlistUrls.remove(p.url);
                  }
                });
              }),
          ]),
          if (b.proxy != null)
            _section(l.updateProxy, [
              _check(
                b.proxy!.hostPort,
                null,
                _proxy,
                (v) => setState(() => _proxy = v == true),
              ),
            ]),
          _section(l.favorites, [
            for (final f in b.favorites)
              _check(
                f['name'] as String? ?? (f['id'] as String),
                null,
                _favoriteIds.contains(f['id']),
                (v) {
                  setState(() {
                    if (v == true) {
                      _favoriteIds.add(f['id'] as String);
                    } else {
                      _favoriteIds.remove(f['id'] as String);
                    }
                  });
                },
              ),
          ]),
          _section(l.syncSecFollowed, [
            for (final keyword in b.followedTitles)
              _check(keyword, null, _followedTitles.contains(keyword), (v) {
                setState(() {
                  if (v == true) {
                    _followedTitles.add(keyword);
                  } else {
                    _followedTitles.remove(keyword);
                  }
                });
              }),
          ]),
          _section(l.syncSecSettings, [
            for (final k in b.settings.keys)
              _check(k, '${b.settings[k]}', _settingKeys.contains(k), (v) {
                setState(() {
                  if (v == true) {
                    _settingKeys.add(k);
                  } else {
                    _settingKeys.remove(k);
                  }
                });
              }),
          ]),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: _applying ? null : _apply,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l.syncApply),
                  if (!unlocked) ...[
                    const SizedBox(width: 8),
                    buildProPill(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
