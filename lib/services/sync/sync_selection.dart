import 'package:xplayer/services/sync/config_bundle.dart';

/// 用户在预览页的勾选。各类别按"标识集合"决定应用哪些。
class SyncSelection {
  final Set<String> playlistUrls;
  final bool proxy;
  final Set<String> favoriteIds;
  final Set<String> settingKeys;
  final Set<String> followedTitles;

  const SyncSelection({
    this.playlistUrls = const {},
    this.proxy = false,
    this.favoriteIds = const {},
    this.settingKeys = const {},
    this.followedTitles = const {},
  });

  factory SyncSelection.all(ConfigBundle b) => SyncSelection(
    playlistUrls: b.playlists
        .where((p) => !isLocalFilePlaylistUrl(p.url))
        .map((p) => p.url)
        .toSet(),
    proxy: b.proxy != null,
    favoriteIds: b.favorites
        .map((f) => f['id'])
        .whereType<String>()
        .toSet(),
    settingKeys: b.settings.keys.toSet(),
    followedTitles: b.followedTitles.toSet(),
  );
}

List<SyncPlaylist> selectedPlaylists(ConfigBundle b, SyncSelection s) => b
    .playlists
    .where((p) => !isLocalFilePlaylistUrl(p.url) && s.playlistUrls.contains(p.url))
    .toList();

/// 过滤掉本机已有(同 url)的播放列表。
List<SyncPlaylist> playlistsToAdd(
  List<SyncPlaylist> picked, {
  required Set<String> existingUrls,
}) => picked
    .where((p) => !isLocalFilePlaylistUrl(p.url) && !existingUrls.contains(p.url))
    .toList();

/// 过滤掉本机已有(同 id)的收藏。
List<Map<String, dynamic>> favoritesToAdd(
  List<Map<String, dynamic>> picked, {
  required Set<String> existingIds,
}) => picked.where((f) => !existingIds.contains(f['id'])).toList();

/// 过滤掉本机已追踪(忽略大小写)的节目关键词。
List<String> followedTitlesToAdd(
  List<String> picked, {
  required Iterable<String> existing,
}) {
  final seen = existing.map((e) => e.trim().toLowerCase()).toSet();
  final out = <String>[];
  for (final raw in picked) {
    final term = raw.trim();
    if (term.isEmpty) continue;
    if (seen.add(term.toLowerCase())) {
      out.add(term);
    }
  }
  return out;
}
