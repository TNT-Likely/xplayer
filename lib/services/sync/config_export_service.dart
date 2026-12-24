import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xplayer/data/repositories/playlist_repository.dart';
import 'package:xplayer/data/repositories/favorites_repository.dart';
import 'package:xplayer/services/update/update_proxy.dart';
import 'package:xplayer/services/sync/config_bundle.dart';
import 'package:xplayer/services/sync/sync_device.dart';

/// 汇总本机配置为 ConfigBundle(供局域网同步与 iCloud 同步共用)。
class ConfigExportService {
  static const String followedTitlesPrefKey = 'guide_studio_followed_titles';

  Future<ConfigBundle> export() async {
    final prefs = await SharedPreferences.getInstance();

    final allPlaylists = await PlaylistRepository().getAllPlaylists();
    final playlists = <SyncPlaylist>[];
    int localSkipped = 0;
    for (final p in allPlaylists) {
      if (isLocalFilePlaylistUrl(p.url)) {
        localSkipped++;
        continue;
      }
      playlists.add(SyncPlaylist(name: p.name, url: p.url, epgUrl: p.epgUrl));
    }

    SyncProxy? proxy;
    final hostPort = await UpdateProxy.get();
    if (hostPort != null && hostPort.isNotEmpty) {
      proxy = SyncProxy(
        hostPort: hostPort,
        useForUpdate: await UpdateProxy.getUseForUpdate(),
        useForSource: await UpdateProxy.getUseForSource(),
      );
    }

    final favorites = (await FavoritesRepository().getAllFavorites())
        .map(
          (c) => <String, dynamic>{
            'id': c.id,
            'name': c.name,
            'logo': c.logo,
            'source': jsonEncode(c.source.map((s) => s.toJson()).toList()),
          },
        )
        .toList();

    final settings = <String, dynamic>{
      'player_use_surface_view': prefs.getBool('player_use_surface_view'),
      'player_use_native_engine': prefs.getBool('player_use_native_engine'),
      'home_show_recent': prefs.getBool('home_show_recent'),
      'home_show_favorites_row': prefs.getBool('home_show_favorites_row'),
      'mini_player_on_exit': prefs.getBool('mini_player_on_exit'),
      'grid_size_level': prefs.getInt('grid_size_level'),
      'theme_color': prefs.getInt('theme_color'),
      'language_code': prefs.getString('language_code'),
      'auto_refresh_channels': prefs.getBool('auto_refresh_channels'),
      'auto_refresh_programmes': prefs.getBool('auto_refresh_programmes'),
    }..removeWhere((_, v) => v == null);

    final followedTitles =
        prefs.getStringList(followedTitlesPrefKey) ?? const <String>[];

    return ConfigBundle(
      deviceName: await syncDeviceName(),
      playlists: playlists,
      proxy: proxy,
      favorites: favorites,
      settings: settings,
      followedTitles: followedTitles,
      localPlaylistsSkipped: localSkipped,
    );
  }
}
