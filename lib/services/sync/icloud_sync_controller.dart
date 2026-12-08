import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xplayer/providers/locale_provider.dart';
import 'package:xplayer/providers/media_provider.dart';
import 'package:xplayer/services/sync/config_bundle.dart';
import 'package:xplayer/services/sync/config_export_service.dart';
import 'package:xplayer/services/sync/config_import_service.dart';
import 'package:xplayer/services/sync/sync_selection.dart';
import 'package:xplayer_storekit/xplayer_storekit.dart';

typedef ExportBundleFn = Future<ConfigBundle> Function();
typedef ImportBundleFn =
    Future<ImportResult> Function(ConfigBundle bundle, SyncSelection selection);

class IcloudSyncController extends ChangeNotifier with WidgetsBindingObserver {
  IcloudSyncController({
    bool? enabled,
    XPlayerIcloudClient? client,
    ExportBundleFn? exportBundle,
    ImportBundleFn? importBundle,
  }) : enabled = enabled ?? isAppleSyncPlatform,
       _client = client ?? XPlayerIcloudClient(),
       _exportBundle = exportBundle ?? (() => ConfigExportService().export()),
       _importBundle =
           importBundle ??
           ((bundle, sel) => ConfigImportService().import(bundle, sel));

  static const String autoSyncPrefKey = 'icloud_auto_sync';
  static const String lastAppliedPrefKey = 'icloud_last_applied_updated_at';
  static const int maxCompressedBytes = 768 * 1024;

  final bool enabled;
  final XPlayerIcloudClient _client;
  final ExportBundleFn _exportBundle;
  final ImportBundleFn _importBundle;

  ProMembership? _membership;
  MediaProvider? _mediaProvider;
  LocaleProvider? _localeProvider;

  bool ready = false;
  bool busy = false;
  bool supported = false;
  bool signedIn = false;
  bool simulator = false;
  bool autoSync = false;
  CloudSnapshotMeta? cloudMeta;
  String? errorCode;

  int localPlaylistsCount = 0;
  int localSkippedFilePlaylists = 0;
  int localFavoritesCount = 0;
  int localFollowedCount = 0;

  String? _lastSyncedFingerprint;
  int _lastAppliedUpdatedAt = 0;
  bool _importingRemote = false;
  bool _started = false;
  bool _disposed = false;
  Timer? _debounce;

  static Uint8List encodeBundle(ConfigBundle bundle) {
    final raw = utf8.encode(jsonEncode(bundle.toJson()));
    return Uint8List.fromList(zlib.encode(raw));
  }

  static ConfigBundle decodeBundle(Uint8List bytes) {
    List<int> decoded;
    try {
      decoded = zlib.decode(bytes);
    } catch (_) {
      decoded = bytes;
    }
    final map = Map<String, dynamic>.from(
      jsonDecode(utf8.decode(decoded)) as Map,
    );
    return ConfigBundle.fromJson(map);
  }

  void bindProviders({
    required ProMembership membership,
    required MediaProvider mediaProvider,
    required LocaleProvider localeProvider,
  }) {
    if (!identical(_mediaProvider, mediaProvider)) {
      _mediaProvider?.removeListener(_onLocalMediaChanged);
      _mediaProvider = mediaProvider;
      if (enabled) {
        _mediaProvider?.addListener(_onLocalMediaChanged);
      }
    }
    _membership = membership;
    _localeProvider = localeProvider;
  }

  Future<void> start() async {
    if (_started) return;
    _started = true;
    if (!enabled) {
      ready = true;
      return;
    }
    WidgetsBinding.instance.addObserver(this);
    _client.setChangeListener(_onExternalCloudChange);
    try {
      final prefs = await SharedPreferences.getInstance();
      autoSync = prefs.getBool(autoSyncPrefKey) ?? false;
      _lastAppliedUpdatedAt = prefs.getInt(lastAppliedPrefKey) ?? 0;
    } catch (_) {}
    await refreshStatus();
    if (autoSync && (_membership?.canUsePro ?? false) && signedIn) {
      unawaited(_syncBidirectionalSilently());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && enabled) {
      unawaited(_handleResume());
    }
  }

  Future<void> _handleResume() async {
    await refreshStatus();
    if (autoSync && (_membership?.canUsePro ?? false) && signedIn) {
      await _pullIfRemoteNewerSilently();
    }
  }

  void _onExternalCloudChange() {
    if (_disposed || !enabled) return;
    unawaited(() async {
      await refreshStatus();
      if (autoSync && (_membership?.canUsePro ?? false) && signedIn) {
        await _pullIfRemoteNewerSilently();
      }
    }());
  }

  void _onLocalMediaChanged() {
    if (_disposed || !enabled || _importingRemote) return;
    final mp = _mediaProvider;
    if (mp != null && mp.isInitializing) return;
    scheduleAutoUpload();
  }

  /// 外部修改追踪词、主题色或设置时可显式触发自动上传节流。
  void scheduleAutoUpload() {
    if (_disposed || !enabled || _importingRemote || !autoSync) return;
    if (!(_membership?.canUsePro ?? false)) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 2), () {
      if (!_disposed && autoSync && (_membership?.canUsePro ?? false)) {
        unawaited(_autoUploadIfChanged());
      }
    });
  }

  Future<void> _autoUploadIfChanged() async {
    if (busy || _importingRemote || !signedIn) return;
    try {
      final bundle = await _exportBundle();
      final fp = bundle.contentFingerprint();
      if (fp == _lastSyncedFingerprint) return;
      await _pushBundleInternal(bundle, fp);
    } catch (_) {}
  }

  Future<void> _syncBidirectionalSilently() async {
    await _pullIfRemoteNewerSilently();
    if (!_disposed) {
      try {
        final local = await _exportBundle();
        _updateLocalSummary(local);
        final fp = local.contentFingerprint();
        if (cloudMeta == null &&
            (local.playlists.isNotEmpty ||
                local.favorites.isNotEmpty ||
                local.followedTitles.isNotEmpty)) {
          await _pushBundleInternal(local, fp);
        } else {
          _lastSyncedFingerprint ??= fp;
        }
      } catch (_) {}
    }
  }

  Future<void> _pullIfRemoteNewerSilently() async {
    final meta = cloudMeta;
    if (meta == null ||
        meta.updatedAt <= 0 ||
        meta.updatedAt <= _lastAppliedUpdatedAt ||
        busy) {
      return;
    }
    try {
      await restoreAll();
    } catch (_) {}
  }

  void _updateLocalSummary(ConfigBundle local) {
    localPlaylistsCount = local.playlists.length;
    localSkippedFilePlaylists = local.localPlaylistsSkipped;
    localFavoritesCount = local.favorites.length;
    localFollowedCount = local.followedTitles.length;
  }

  Future<void> refreshStatus() async {
    if (!enabled) {
      ready = true;
      notifyListeners();
      return;
    }
    try {
      final results = await Future.wait<dynamic>([
        _client.status(),
        _exportBundle(),
      ]);
      if (_disposed) return;
      final state = results[0] as CloudAccountState;
      final local = results[1] as ConfigBundle;
      supported = state.supported;
      signedIn = state.signedIn;
      simulator = state.simulator;
      cloudMeta = state.meta;
      _updateLocalSummary(local);
      errorCode = null;
    } on PlatformException catch (e) {
      errorCode = e.code;
    } catch (_) {
      errorCode = 'sync_error';
    } finally {
      if (!_disposed) {
        ready = true;
        notifyListeners();
      }
    }
  }

  Future<String> uploadNow() async {
    if (!enabled || busy) return 'unavailable';
    busy = true;
    errorCode = null;
    notifyListeners();
    try {
      final bundle = await _exportBundle();
      _updateLocalSummary(bundle);
      final fp = bundle.contentFingerprint();
      await _pushBundleInternal(bundle, fp);
      return 'uploaded';
    } on PlatformException catch (e) {
      errorCode = e.code;
      return e.code;
    } catch (_) {
      errorCode = 'sync_error';
      return 'sync_error';
    } finally {
      if (!_disposed) {
        busy = false;
        notifyListeners();
      }
    }
  }

  Future<void> _pushBundleInternal(ConfigBundle bundle, String fp) async {
    final encoded = encodeBundle(bundle);
    if (encoded.length > maxCompressedBytes) {
      throw PlatformException(code: 'payload_too_large');
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final meta = CloudSnapshotMeta(
      updatedAt: now,
      deviceName: bundle.deviceName,
      playlistsCount: bundle.playlists.length,
      favoritesCount: bundle.favorites.length,
      followedCount: bundle.followedTitles.length,
      settingsCount: bundle.settings.length + (bundle.proxy != null ? 1 : 0),
    );
    final next = await _client.push(payload: encoded, meta: meta);
    supported = next.supported;
    signedIn = next.signedIn;
    simulator = next.simulator;
    cloudMeta = next.meta ?? meta;
    _lastSyncedFingerprint = fp;
    _lastAppliedUpdatedAt = cloudMeta!.updatedAt;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(lastAppliedPrefKey, _lastAppliedUpdatedAt);
    } catch (_) {}
    if (!_disposed) notifyListeners();
  }

  Future<ConfigBundle?> pullBundle() async {
    if (!enabled) return null;
    final snapshot = await _client.pull();
    if (snapshot == null) return null;
    if (snapshot.meta != null) {
      cloudMeta = snapshot.meta;
    }
    return decodeBundle(snapshot.bytes);
  }

  Future<ImportResult?> restoreAll() async {
    if (!enabled || busy) return null;
    busy = true;
    _importingRemote = true;
    errorCode = null;
    notifyListeners();
    try {
      final snapshot = await _client.pull();
      if (snapshot == null) {
        errorCode = 'empty_cloud';
        return null;
      }
      final bundle = decodeBundle(snapshot.bytes);
      final res = await _importBundle(bundle, SyncSelection.all(bundle));
      await reloadImportedAppState(
        mediaProvider: _mediaProvider,
        localeProvider: _localeProvider,
      );
      final mergedLocal = await _exportBundle();
      _updateLocalSummary(mergedLocal);
      _lastSyncedFingerprint = mergedLocal.contentFingerprint();
      final ts =
          snapshot.meta?.updatedAt ?? DateTime.now().millisecondsSinceEpoch;
      _lastAppliedUpdatedAt = ts;
      if (snapshot.meta != null) cloudMeta = snapshot.meta;
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(lastAppliedPrefKey, _lastAppliedUpdatedAt);
      } catch (_) {}
      return res;
    } on PlatformException catch (e) {
      errorCode = e.code;
      return null;
    } catch (_) {
      errorCode = 'sync_error';
      return null;
    } finally {
      _importingRemote = false;
      if (!_disposed) {
        busy = false;
        notifyListeners();
      }
    }
  }

  Future<void> markRemoteApplied(int? updatedAt) async {
    final local = await _exportBundle();
    _updateLocalSummary(local);
    _lastSyncedFingerprint = local.contentFingerprint();
    if (updatedAt != null && updatedAt > 0) {
      _lastAppliedUpdatedAt = updatedAt;
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(lastAppliedPrefKey, updatedAt);
      } catch (_) {}
    }
    if (!_disposed) notifyListeners();
  }

  Future<void> setAutoSync(bool value) async {
    autoSync = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(autoSyncPrefKey, value);
    } catch (_) {}
    if (value && (_membership?.canUsePro ?? false)) {
      await refreshStatus();
      if (signedIn) {
        await _syncBidirectionalSilently();
      }
    } else {
      _debounce?.cancel();
    }
  }

  Future<String> clearCloud() async {
    if (!enabled || busy) return 'unavailable';
    busy = true;
    errorCode = null;
    notifyListeners();
    try {
      final next = await _client.clear();
      supported = next.supported;
      signedIn = next.signedIn;
      simulator = next.simulator;
      cloudMeta = next.meta;
      _lastSyncedFingerprint = null;
      _lastAppliedUpdatedAt = 0;
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(lastAppliedPrefKey);
      } catch (_) {}
      return 'cleared';
    } on PlatformException catch (e) {
      errorCode = e.code;
      return e.code;
    } catch (_) {
      errorCode = 'sync_error';
      return 'sync_error';
    } finally {
      if (!_disposed) {
        busy = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    _mediaProvider?.removeListener(_onLocalMediaChanged);
    if (enabled && _started) {
      WidgetsBinding.instance.removeObserver(this);
      _client.setChangeListener(null);
    }
    super.dispose();
  }
}
