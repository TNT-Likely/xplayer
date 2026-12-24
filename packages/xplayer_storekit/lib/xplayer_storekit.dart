import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

enum ProPlan {
  lifetime,
  yearly,
  monthly;

  String get productId => 'com.tntlikely.xplayer.pro.$name';
}

bool get isAppleMembershipBuild =>
    const bool.fromEnvironment('APPLE_MEMBERSHIP') &&
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS);

bool get isAppleSyncPlatform =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS);

class CloudSnapshotMeta {
  const CloudSnapshotMeta({
    required this.updatedAt,
    required this.deviceName,
    required this.playlistsCount,
    required this.favoritesCount,
    required this.followedCount,
    required this.settingsCount,
  });

  final int updatedAt;
  final String deviceName;
  final int playlistsCount;
  final int favoritesCount;
  final int followedCount;
  final int settingsCount;

  Map<String, dynamic> toMap() => {
    'updatedAt': updatedAt,
    'deviceName': deviceName,
    'playlistsCount': playlistsCount,
    'favoritesCount': favoritesCount,
    'followedCount': followedCount,
    'settingsCount': settingsCount,
    'schemaVersion': 1,
  };

  factory CloudSnapshotMeta.fromMap(Map<dynamic, dynamic> raw) =>
      CloudSnapshotMeta(
        updatedAt: (raw['updatedAt'] as num?)?.toInt() ?? 0,
        deviceName: raw['deviceName'] as String? ?? 'Unknown',
        playlistsCount: (raw['playlistsCount'] as num?)?.toInt() ?? 0,
        favoritesCount: (raw['favoritesCount'] as num?)?.toInt() ?? 0,
        followedCount: (raw['followedCount'] as num?)?.toInt() ?? 0,
        settingsCount: (raw['settingsCount'] as num?)?.toInt() ?? 0,
      );
}

class CloudAccountState {
  const CloudAccountState({
    required this.supported,
    required this.signedIn,
    this.simulator = false,
    this.meta,
  });

  final bool supported;
  final bool signedIn;
  final bool simulator;
  final CloudSnapshotMeta? meta;

  factory CloudAccountState.fromMap(Map<dynamic, dynamic>? raw) {
    if (raw == null) {
      return const CloudAccountState(supported: false, signedIn: false);
    }
    final metaRaw = raw['meta'];
    return CloudAccountState(
      supported: raw['supported'] == true,
      signedIn: raw['signedIn'] == true,
      simulator: raw['simulator'] == true,
      meta: metaRaw is Map ? CloudSnapshotMeta.fromMap(metaRaw) : null,
    );
  }
}

class CloudSnapshotPayload {
  const CloudSnapshotPayload({required this.bytes, this.meta});

  final Uint8List bytes;
  final CloudSnapshotMeta? meta;
}

class XPlayerIcloudClient {
  XPlayerIcloudClient({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('xplayer/icloud');

  final MethodChannel _channel;
  VoidCallback? _onChanged;

  void setChangeListener(VoidCallback? onChanged) {
    _onChanged = onChanged;
    if (onChanged == null) {
      _channel.setMethodCallHandler(null);
      return;
    }
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'changed') {
        _onChanged?.call();
      }
    });
  }

  Future<CloudAccountState> status() async {
    final raw = await _channel.invokeMapMethod<String, dynamic>('status');
    return CloudAccountState.fromMap(raw);
  }

  Future<CloudAccountState> push({
    required Uint8List payload,
    required CloudSnapshotMeta meta,
  }) async {
    final raw = await _channel.invokeMapMethod<String, dynamic>('push', {
      'payload': payload,
      'meta': meta.toMap(),
    });
    return CloudAccountState.fromMap(raw);
  }

  Future<CloudSnapshotPayload?> pull() async {
    final raw = await _channel.invokeMapMethod<String, dynamic>('pull');
    if (raw == null) return null;
    final bytes = raw['payload'];
    if (bytes is! Uint8List) return null;
    final metaRaw = raw['meta'];
    return CloudSnapshotPayload(
      bytes: bytes,
      meta: metaRaw is Map ? CloudSnapshotMeta.fromMap(metaRaw) : null,
    );
  }

  Future<CloudAccountState> clear() async {
    final raw = await _channel.invokeMapMethod<String, dynamic>('clear');
    return CloudAccountState.fromMap(raw);
  }
}

/// Apple is the source of truth. Prices and entitlements load independently so
/// a failed storefront request never clears a verified offline entitlement.
class ProMembership extends ChangeNotifier with WidgetsBindingObserver {
  ProMembership({this.storeBuild = true, MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('xplayer/membership');

  final bool storeBuild;
  final MethodChannel _channel;
  Map<String, String> prices = {};
  Set<String> active = {};
  bool legacyLan = false;
  bool supported = true;
  bool ready = false;
  bool busy = false;
  bool stateFailed = false;
  bool _disposed = false;
  Timer? _expiry;
  int _stateRequest = 0;
  int _priceRequest = 0;

  bool get canUsePro => !storeBuild || active.isNotEmpty;
  bool get canUseLanPro => canUsePro || legacyLan;
  bool get lifetime => active.contains(ProPlan.lifetime.productId);
  bool get subscribed => active.any((key) => key != ProPlan.lifetime.productId);

  void start() {
    if (!storeBuild) {
      ready = true;
      return;
    }
    WidgetsBinding.instance.addObserver(this);
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'changed') await refresh();
    });
    unawaited(refresh());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && storeBuild) {
      unawaited(refresh());
      if (prices.isNotEmpty) unawaited(loadPrices());
    }
  }

  Future<void> refresh() async {
    if (!storeBuild) return;
    final request = ++_stateRequest;
    try {
      final data = await _channel.invokeMapMethod<String, dynamic>('state');
      if (_disposed || request != _stateRequest || data == null) return;
      supported = data['supported'] == true;
      active = Set<String>.from(data['active'] as List);
      legacyLan = data['legacyLan'] == true;
      stateFailed = false;
      _expiry?.cancel();
      final until = data['expires'] as int?;
      if (until != null) {
        final ms = until - DateTime.now().millisecondsSinceEpoch;
        // A signed billing-grace entitlement can outlive the original period.
        _expiry = Timer(
          ms > 0
              ? Duration(milliseconds: ms + 250)
              : const Duration(minutes: 1),
          refresh,
        );
      }
    } on PlatformException {
      if (request == _stateRequest) stateFailed = true;
    } finally {
      if (!_disposed && request == _stateRequest) {
        ready = true;
        notifyListeners();
      }
    }
  }

  Future<void> loadPrices() async {
    if (!storeBuild) return;
    final request = ++_priceRequest;
    Map<String, String> next;
    try {
      next = await _channel.invokeMapMethod<String, String>('products') ?? {};
    } on PlatformException {
      next = {};
    }
    if (!_disposed && request == _priceRequest) {
      prices = next;
      notifyListeners();
    }
  }

  Future<String> buy(ProPlan plan) async {
    if (busy ||
        !ready ||
        stateFailed ||
        lifetime ||
        active.contains(plan.productId) ||
        !prices.containsKey(plan.productId)) {
      return 'unavailable';
    }
    busy = true;
    notifyListeners();
    try {
      final status = await _channel.invokeMethod<String>('buy', plan.productId);
      if (status == 'purchased') await refresh();
      return status ?? 'unavailable';
    } on PlatformException catch (e) {
      return e.code;
    } finally {
      if (!_disposed) {
        busy = false;
        notifyListeners();
      }
    }
  }

  Future<String> restore() async {
    if (busy) return 'unavailable';
    busy = true;
    notifyListeners();
    try {
      await _channel.invokeMethod('restore');
      await refresh();
      if (stateFailed) return 'store_error';
      return active.isEmpty ? 'nothing' : 'restored';
    } on PlatformException catch (e) {
      return e.code;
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
    _expiry?.cancel();
    if (storeBuild) {
      WidgetsBinding.instance.removeObserver(this);
      _channel.setMethodCallHandler(null);
    }
    super.dispose();
  }
}
