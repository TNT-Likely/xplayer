import 'package:flutter_test/flutter_test.dart';
import 'package:xplayer/services/sync/config_bundle.dart';

void main() {
  test('toJson/fromJson 往返等值（含追踪词与跳过本机文件计数）', () {
    const b = ConfigBundle(
      version: 1,
      deviceName: '客厅TV',
      playlists: [
        SyncPlaylist(
          name: 'A',
          url: 'http://a/x.m3u',
          epgUrl: 'http://a/e.xml',
        ),
      ],
      proxy: SyncProxy(
        hostPort: '192.168.1.2:7890',
        useForUpdate: true,
        useForSource: false,
      ),
      favorites: [
        {'id': 'c1', 'name': 'CCTV1', 'logo': null, 'source': '[]'},
      ],
      settings: {'gridSizeLevel': 3, 'locale': 'zh'},
      followedTitles: ['NBA', '欧冠'],
      localPlaylistsSkipped: 2,
    );
    final b2 = ConfigBundle.fromJson(b.toJson());
    expect(b2.deviceName, '客厅TV');
    expect(b2.playlists.single.url, 'http://a/x.m3u');
    expect(b2.proxy!.hostPort, '192.168.1.2:7890');
    expect(b2.favorites.single['id'], 'c1');
    expect(b2.settings['gridSizeLevel'], 3);
    expect(b2.followedTitles, ['NBA', '欧冠']);
    expect(b2.localPlaylistsSkipped, 2);
  });

  test('缺失类别容错', () {
    final b = ConfigBundle.fromJson({'version': 1, 'deviceName': 'x'});
    expect(b.playlists, isEmpty);
    expect(b.proxy, isNull);
    expect(b.favorites, isEmpty);
    expect(b.settings, isEmpty);
    expect(b.followedTitles, isEmpty);
    expect(b.localPlaylistsSkipped, 0);
  });

  test('识别本机文件路径列表与确定性指纹', () {
    expect(isLocalFilePlaylistUrl('file:///Users/demo/a.m3u'), isTrue);
    expect(isLocalFilePlaylistUrl('/var/mobile/Containers/a.m3u'), isTrue);
    expect(isLocalFilePlaylistUrl(r'C:\tv\list.m3u'), isTrue);
    expect(isLocalFilePlaylistUrl('https://example.com/live.m3u8'), isFalse);

    const a = ConfigBundle(
      deviceName: 'iPhone',
      playlists: [
        SyncPlaylist(name: 'B', url: 'https://b/1.m3u'),
        SyncPlaylist(name: 'A', url: 'https://a/1.m3u'),
      ],
      followedTitles: ['World Cup', 'nba'],
    );
    const b = ConfigBundle(
      deviceName: 'MacBook Pro',
      playlists: [
        SyncPlaylist(name: 'A', url: 'https://a/1.m3u'),
        SyncPlaylist(name: 'B', url: 'https://b/1.m3u'),
      ],
      followedTitles: ['nba', 'World Cup'],
      localPlaylistsSkipped: 1,
    );
    expect(a.contentFingerprint(), b.contentFingerprint());
  });
}
