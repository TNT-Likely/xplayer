import 'dart:convert';

/// 判断播放列表地址是否为本机文件路径(file:// 或绝对路径),不可跨设备直接使用。
bool isLocalFilePlaylistUrl(String url) {
  final trimmed = url.trim();
  if (trimmed.isEmpty) return true;
  if (trimmed.startsWith('/')) return true;
  if (RegExp(r'^[a-zA-Z]:[\\/]').hasMatch(trimmed)) return true;
  final uri = Uri.tryParse(trimmed);
  if (uri != null && uri.scheme.toLowerCase() == 'file') return true;
  return false;
}

class SyncPlaylist {
  final String name;
  final String url;
  final String? epgUrl;
  const SyncPlaylist({required this.name, required this.url, this.epgUrl});
  Map<String, dynamic> toJson() => {'name': name, 'url': url, 'epgUrl': epgUrl};
  factory SyncPlaylist.fromJson(Map<String, dynamic> j) => SyncPlaylist(
    name: j['name'] as String? ?? '',
    url: j['url'] as String? ?? '',
    epgUrl: j['epgUrl'] as String?,
  );
}

class SyncProxy {
  final String hostPort;
  final bool useForUpdate;
  final bool useForSource;
  const SyncProxy({
    required this.hostPort,
    required this.useForUpdate,
    required this.useForSource,
  });
  Map<String, dynamic> toJson() => {
    'hostPort': hostPort,
    'useForUpdate': useForUpdate,
    'useForSource': useForSource,
  };
  factory SyncProxy.fromJson(Map<String, dynamic> j) => SyncProxy(
    hostPort: j['hostPort'] as String? ?? '',
    useForUpdate: j['useForUpdate'] == true,
    useForSource: j['useForSource'] == true,
  );
}

/// 跨设备同步的配置包。缺失类别整体省略。
class ConfigBundle {
  final int version;
  final String deviceName;
  final List<SyncPlaylist> playlists;
  final SyncProxy? proxy;
  final List<Map<String, dynamic>> favorites;
  final Map<String, dynamic> settings;
  final List<String> followedTitles;
  final int localPlaylistsSkipped;

  const ConfigBundle({
    this.version = 1,
    required this.deviceName,
    this.playlists = const [],
    this.proxy,
    this.favorites = const [],
    this.settings = const {},
    this.followedTitles = const [],
    this.localPlaylistsSkipped = 0,
  });

  Map<String, dynamic> toJson() => {
    'version': version,
    'deviceName': deviceName,
    'playlists': playlists.map((p) => p.toJson()).toList(),
    if (proxy != null) 'proxy': proxy!.toJson(),
    'favorites': favorites,
    'settings': settings,
    if (followedTitles.isNotEmpty) 'followedTitles': followedTitles,
    if (localPlaylistsSkipped > 0)
      'localPlaylistsSkipped': localPlaylistsSkipped,
  };

  /// 用于自动云同步变更检测的确定性指纹(忽略设备名与仅展示计数)。
  String contentFingerprint() {
    final sortedPlaylists = [...playlists]
      ..sort((a, b) => a.url.compareTo(b.url));
    final sortedFavs = [...favorites]
      ..sort(
        (a, b) =>
            (a['id'] as String? ?? '').compareTo(b['id'] as String? ?? ''),
      );
    final sortedSettingKeys = settings.keys.toList()..sort();
    final sortedFollowed = followedTitles.map((e) => e.trim()).toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return jsonEncode({
      'playlists': sortedPlaylists.map((p) => p.toJson()).toList(),
      'proxy': proxy?.toJson(),
      'favorites': sortedFavs,
      'settings': {for (final k in sortedSettingKeys) k: settings[k]},
      'followedTitles': sortedFollowed,
    });
  }

  factory ConfigBundle.fromJson(Map<String, dynamic> j) => ConfigBundle(
    version: (j['version'] as num?)?.toInt() ?? 1,
    deviceName: j['deviceName'] as String? ?? 'Unknown',
    playlists: (j['playlists'] as List? ?? [])
        .map((e) => SyncPlaylist.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
    proxy: j['proxy'] == null
        ? null
        : SyncProxy.fromJson(Map<String, dynamic>.from(j['proxy'])),
    favorites: (j['favorites'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e))
        .toList(),
    settings: j['settings'] == null
        ? const {}
        : Map<String, dynamic>.from(j['settings']),
    followedTitles: (j['followedTitles'] as List? ?? [])
        .map((e) => e.toString())
        .where((e) => e.trim().isNotEmpty)
        .toList(),
    localPlaylistsSkipped: (j['localPlaylistsSkipped'] as num?)?.toInt() ?? 0,
  );
}
