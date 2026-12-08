import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xplayer/services/sync/config_bundle.dart';
import 'package:xplayer/services/sync/config_import_service.dart';
import 'package:xplayer/services/sync/icloud_sync_controller.dart';
import 'package:xplayer/services/sync/sync_selection.dart';
import 'package:xplayer_storekit/xplayer_storekit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('zlib 压缩解码往返完整保留列表、收藏、设置与追踪词', () {
    const original = ConfigBundle(
      deviceName: 'iPhone 17 Pro',
      playlists: [
        SyncPlaylist(
          name: '主源',
          url: 'https://example.com/main.m3u',
          epgUrl: 'https://example.com/epg.xml',
        ),
      ],
      favorites: [
        {'id': 'ch-1', 'name': '新闻台', 'logo': null, 'source': '[]'},
      ],
      settings: {'grid_size_level': 2, 'language_code': 'zh'},
      followedTitles: ['欧冠', 'F1'],
      localPlaylistsSkipped: 1,
    );

    final bytes = IcloudSyncController.encodeBundle(original);
    final decoded = IcloudSyncController.decodeBundle(bytes);
    expect(decoded.deviceName, 'iPhone 17 Pro');
    expect(decoded.playlists.single.epgUrl, 'https://example.com/epg.xml');
    expect(decoded.favorites.single['name'], '新闻台');
    expect(decoded.followedTitles, ['欧冠', 'F1']);
    expect(decoded.localPlaylistsSkipped, 1);
  });

  test('iCloud 上传、拉取合并、清除与未登录状态处理', () async {
    SharedPreferences.setMockInitialValues({});
    const cloudChannel = MethodChannel('xplayer/test-icloud');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    var signedIn = false;
    Uint8List? storedPayload;
    Map<String, dynamic>? storedMeta;

    messenger.setMockMethodCallHandler(cloudChannel, (call) async {
      switch (call.method) {
        case 'status':
          return {
            'supported': true,
            'signedIn': signedIn,
            'simulator': true,
            if (signedIn && storedPayload != null && storedMeta != null)
              'meta': storedMeta,
          };
        case 'push':
          if (!signedIn) {
            throw PlatformException(code: 'no_account');
          }
          final args = Map<String, dynamic>.from(call.arguments as Map);
          storedPayload = args['payload'] as Uint8List;
          storedMeta = Map<String, dynamic>.from(args['meta'] as Map);
          return {
            'supported': true,
            'signedIn': true,
            'simulator': true,
            'meta': storedMeta,
          };
        case 'pull':
          if (!signedIn) {
            throw PlatformException(code: 'no_account');
          }
          return {
            if (storedPayload != null) 'payload': storedPayload,
            if (storedMeta != null) 'meta': storedMeta,
          };
        case 'clear':
          storedPayload = null;
          storedMeta = null;
          return {'supported': true, 'signedIn': signedIn, 'simulator': true};
      }
      return null;
    });

    ConfigBundle? importedBundle;
    SyncSelection? importedSelection;
    var localBundle = const ConfigBundle(
      deviceName: 'MacBook Pro',
      playlists: [SyncPlaylist(name: 'Sports', url: 'https://tv.example/s.m3u')],
      favorites: [
        {'id': 'sp1', 'name': 'Sports 1', 'logo': null, 'source': '[]'},
      ],
      followedTitles: ['Finals'],
      localPlaylistsSkipped: 2,
    );

    final controller = IcloudSyncController(
      enabled: true,
      client: XPlayerIcloudClient(channel: cloudChannel),
      exportBundle: () async => localBundle,
      importBundle: (b, sel) async {
        importedBundle = b;
        importedSelection = sel;
        return ImportResult(
          sel.playlistUrls.length,
          0,
          sel.favoriteIds.length,
          0,
          false,
          sel.settingKeys.length,
          sel.followedTitles.length,
        );
      },
    );

    addTearDown(() {
      controller.dispose();
      messenger.setMockMethodCallHandler(cloudChannel, null);
    });

    await controller.start();
    expect(controller.ready, isTrue);
    expect(controller.signedIn, isFalse);
    expect(controller.localPlaylistsCount, 1);
    expect(controller.localSkippedFilePlaylists, 2);
    expect(await controller.uploadNow(), 'no_account');

    signedIn = true;
    await controller.refreshStatus();
    expect(controller.signedIn, isTrue);
    expect(controller.cloudMeta, isNull);

    expect(await controller.uploadNow(), 'uploaded');
    expect(controller.cloudMeta?.deviceName, 'MacBook Pro');
    expect(controller.cloudMeta?.playlistsCount, 1);
    expect(controller.cloudMeta?.favoritesCount, 1);
    expect(controller.cloudMeta?.followedCount, 1);

    final res = await controller.restoreAll();
    expect(res, isNotNull);
    expect(res!.playlistsAdded, 1);
    expect(res.favoritesAdded, 1);
    expect(res.followedAdded, 1);
    expect(importedBundle?.playlists.single.name, 'Sports');
    expect(importedSelection?.followedTitles, {'Finals'});

    expect(await controller.clearCloud(), 'cleared');
    expect(controller.cloudMeta, isNull);
  });
}
