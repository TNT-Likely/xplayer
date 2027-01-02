import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xplayer/data/models/channel_model.dart';
import 'package:xplayer/data/models/programme_model.dart';
import 'package:xplayer/localization/app_localizations.dart';
import 'package:xplayer/presentation/screens/guide_studio.dart';
import 'package:xplayer/presentation/screens/home.dart';
import 'package:xplayer/presentation/screens/icloud_sync_screen.dart';
import 'package:xplayer/presentation/screens/lan_sync_preview_screen.dart';
import 'package:xplayer/presentation/screens/remote_input.dart';
import 'package:xplayer/presentation/widgets/cast_device_sheet.dart';
import 'package:xplayer/presentation/widgets/channel_filter_dialog.dart';
import 'package:xplayer/providers/cast_provider.dart';
import 'package:xplayer/providers/global_provider.dart';
import 'package:xplayer/providers/locale_provider.dart';
import 'package:xplayer/providers/media_provider.dart';
import 'package:xplayer/providers/mini_player_controller.dart';
import 'package:xplayer/providers/remote_provider.dart';
import 'package:xplayer/services/cast/dlna_device.dart';
import 'package:xplayer/services/guide_catalog.dart';
import 'package:xplayer/services/remote/remote_protocol.dart';
import 'package:xplayer/services/sync/config_bundle.dart';
import 'package:xplayer/services/sync/icloud_sync_controller.dart';
import 'package:xplayer/utils/player_settings.dart';
import 'package:xplayer_storekit/xplayer_storekit.dart';

class _TrackingMediaProvider extends MediaProvider {
  int refreshProgrammesCalls = 0;

  @override
  Future<void> refreshProgrammes() async {
    refreshProgrammesCalls++;
  }
}

class _StubGlobalProvider extends GlobalProvider {
  @override
  Future<void> loadDeviceInfo() async {}

  @override
  bool get isMobile => true;

  @override
  bool get isTV => false;
}

class _FakeRemoteProvider extends RemoteProvider {
  _FakeRemoteProvider(this._device);

  final RemoteDeviceInfo _device;
  final List<String> sentTexts = [];

  @override
  Future<void> startDiscovery() async {}

  @override
  Future<void> startServer({String serviceName = 'XPlayer TV'}) async {}

  @override
  List<RemoteDeviceInfo> get devices => [_device];

  @override
  RemoteDeviceInfo? get current => _device;

  @override
  bool get isConnected => true;

  @override
  Future<bool> sendText(String text) async {
    sentTexts.add(text);
    return true;
  }
}

class _FakeCastProvider extends CastProvider {
  _FakeCastProvider(this._fakeDevices);

  final List<DlnaDevice> _fakeDevices;
  final List<DlnaDevice> castedDevices = [];

  @override
  List<DlnaDevice> get devices => _fakeDevices;

  @override
  Future<void> refresh() async {}

  @override
  Future<bool> castTo(
    DlnaDevice device, {
    required String url,
    required String title,
  }) async {
    castedDevices.add(device);
    return true;
  }
}

Future<ProMembership> _createMockStore(
  String channelName, {
  List<String> active = const [],
  bool legacyLan = false,
}) async {
  final channel = MethodChannel(channelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (call) async {
    if (call.method == 'products') {
      return {
        ProPlan.lifetime.productId: '¥30.00',
        ProPlan.yearly.productId: '¥22.00',
        ProPlan.monthly.productId: '¥6.00',
      };
    }
    return {'supported': true, 'active': active, 'legacyLan': legacyLan};
  });
  final store = ProMembership(channel: channel);
  await store.refresh();
  addTearDown(() {
    store.dispose();
    messenger.setMockMethodCallHandler(channel, null);
  });
  return store;
}

Widget _localizedApp(Widget home, {Locale locale = const Locale('zh')}) {
  return MaterialApp(
    key: UniqueKey(),
    locale: locale,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: const [Locale('en'), Locale('zh')],
    home: home,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'programme matches use the imported channel IDs and skip ended shows',
    () {
      final now = DateTime.utc(2026, 11, 27, 12);
      final catalog = GuideCatalog([
        GuideChannel(Channel(id: 'ONE', name: 'Science', source: []), 'Home'),
        GuideChannel(Channel(id: 'TWO', name: 'Music', source: []), 'Travel'),
      ]);
      Programme show(String id, String title, int start, int end) => Programme(
        channel: id,
        title: title,
        start: now.add(Duration(minutes: start)),
        stop: now.add(Duration(minutes: end)),
      );
      final items = [
        show('two', 'Piano Recital', 20, 40),
        show('one', 'Deep Ocean', -5, 5),
        show('one', 'Ocean Yesterday', -10, 0),
        show('missing', 'Ocean', 0, 5),
      ];
      expect(catalog.findChannels('MUS').single.playlistName, 'Travel');
      expect(
        catalog.findShows(items, [' OCEAN ', 'piano'], now).map((s) => s.title),
        ['Deep Ocean', 'Piano Recital'],
      );
      expect(catalog.findShows(items, ['no match'], now), isEmpty);
    },
  );

  test(
    'storefront errors preserve signed access and restored expirations clear it',
    () async {
      const channel = MethodChannel('xplayer/test-store');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final plan = ProPlan.monthly.productId;
      var entitled = true;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'products') throw PlatformException(code: 'offline');
        return {
          'supported': true,
          'active': [if (entitled) plan],
          'legacyLan': false,
        };
      });
      final store = ProMembership(channel: channel);
      addTearDown(() {
        store.dispose();
        messenger.setMockMethodCallHandler(channel, null);
      });
      await store.refresh();
      expect(store.canUsePro, isTrue);
      expect(store.canUseLanPro, isTrue);
      await store.loadPrices();
      expect(store.prices, isEmpty);
      expect(store.canUsePro, isTrue);
      entitled = false;
      expect(await store.restore(), 'nothing');
      expect(store.canUsePro, isFalse);
      expect(store.canUseLanPro, isFalse);
      expect(await store.buy(ProPlan.lifetime), 'unavailable');
    },
  );

  test(
    'pre-2.8.0 legacy users retain LAN features while full Pro stays gated',
    () async {
      const channel = MethodChannel('xplayer/test-store-legacy');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        return {'supported': true, 'active': <String>[], 'legacyLan': true};
      });
      final store = ProMembership(channel: channel);
      addTearDown(() {
        store.dispose();
        messenger.setMockMethodCallHandler(channel, null);
      });
      await store.refresh();
      expect(store.legacyLan, isTrue);
      expect(store.canUseLanPro, isTrue);
      expect(store.canUsePro, isFalse);
    },
  );

  test('community builds open all tools without starting StoreKit', () {
    final store = ProMembership(storeBuild: false)..start();
    addTearDown(store.dispose);
    expect(store.ready, isTrue);
    expect(store.canUsePro, isTrue);
    expect(store.canUseLanPro, isTrue);
  });

  testWidgets(
    'LAN sync preview gates apply behind Pro membership screen with 5-feature copy',
    (tester) async {
      final store = await _createMockStore('xplayer/test-store-ui');
      const bundle = ConfigBundle(
        deviceName: 'Old Phone',
        playlists: [SyncPlaylist(name: 'Demo', url: 'https://demo/live.m3u')],
        localPlaylistsSkipped: 1,
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<ProMembership>.value(
          value: store,
          child: _localizedApp(const LanSyncPreviewScreen(bundle: bundle)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PRO'), findsOneWidget);
      expect(find.textContaining('file://'), findsOneWidget);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(find.text('XPlayer Pro'), findsOneWidget);
      expect(find.text('跨设备配置快照与选择性恢复'), findsOneWidget);
      expect(find.text('局域网多设备配置同步'), findsOneWidget);
      expect(find.textContaining('Android'), findsNothing);
      expect(find.textContaining('Windows'), findsNothing);
      expect(find.text('手机传送长链接到电视'), findsOneWidget);
      expect(find.text('DLNA 一键投屏电视'), findsOneWidget);
      expect(find.text('节目关键词追踪'), findsOneWidget);
      // 免费基线功能不得出现在 Pro 权益列表中
      expect(find.text('返回首页小窗续播'), findsNothing);
      expect(find.text('启动时自动更新源与节目单'), findsNothing);
      expect(find.text('¥30.00'), findsOneWidget);
    },
  );

  testWidgets(
    'legacy pre-2.8.0 users unlock LAN sync apply while cloud snapshot selective restore stays gated',
    (tester) async {
      final store = await _createMockStore(
        'xplayer/test-store-legacy-preview',
        legacyLan: true,
      );
      const bundle = ConfigBundle(
        deviceName: 'Living Room TV',
        playlists: [SyncPlaylist(name: 'Demo', url: 'https://demo/live.m3u')],
      );

      // 局域网同步（requireFullPro: false）：老用户自动放行，不展示 PRO 标签
      await tester.pumpWidget(
        ChangeNotifierProvider<ProMembership>.value(
          value: store,
          child: _localizedApp(const LanSyncPreviewScreen(bundle: bundle)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('PRO'), findsNothing);

      // 云端配置快照勾选恢复（requireFullPro: true）：仍需完整 Pro
      await tester.pumpWidget(
        ChangeNotifierProvider<ProMembership>.value(
          value: store,
          child: _localizedApp(
            const LanSyncPreviewScreen(bundle: bundle, requireFullPro: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('PRO'), findsOneWidget);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
      expect(find.text('XPlayer Pro'), findsOneWidget);
    },
  );

  testWidgets(
    'AutoRefreshDialog is free for non-Pro users without PRO pills or paywall',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final store = await _createMockStore('xplayer/test-store-autorefresh');
      final media = MediaProvider();
      addTearDown(media.dispose);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ProMembership>.value(value: store),
            ChangeNotifierProvider<MediaProvider>.value(value: media),
          ],
          child: _localizedApp(const Scaffold(body: AutoRefreshDialog())),
        ),
      );
      await tester.pumpAndSettle();

      expect(store.canUsePro, isFalse);
      expect(store.canUseLanPro, isFalse);
      expect(find.text('PRO'), findsNothing);

      var switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
      expect(switches.length, 2);
      expect(switches.every((s) => s.value == true), isTrue);

      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      expect(media.autoRefreshChannels, isFalse);
      expect(find.text('XPlayer Pro'), findsNothing);

      await tester.tap(find.byType(Switch).last);
      await tester.pumpAndSettle();
      expect(media.autoRefreshProgrammes, isFalse);
      expect(find.text('XPlayer Pro'), findsNothing);
    },
  );

  testWidgets(
    'HomeScreen drawer exposes auto-refresh and mini-player freely for non-Pro users',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      miniPlayerOnExit.value = true;
      addTearDown(() => miniPlayerOnExit.value = true);

      final store = await _createMockStore('xplayer/test-store-drawer');
      final media = _TrackingMediaProvider();
      final localeProvider = LocaleProvider();
      final globalProvider = _StubGlobalProvider();
      final remoteProvider = _FakeRemoteProvider(
        RemoteDeviceInfo(id: 'tv1', name: 'TV', host: '192.168.1.9', port: 9999),
      );
      final miniController = MiniPlayerController();
      addTearDown(() {
        media.dispose();
        localeProvider.dispose();
        globalProvider.dispose();
        remoteProvider.dispose();
        miniController.dispose();
      });

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ProMembership>.value(value: store),
            ChangeNotifierProvider<MediaProvider>.value(value: media),
            ChangeNotifierProvider<LocaleProvider>.value(value: localeProvider),
            ChangeNotifierProvider<GlobalProvider>.value(value: globalProvider),
            ChangeNotifierProvider<RemoteProvider>.value(value: remoteProvider),
            ChangeNotifierProvider<MiniPlayerController>.value(
              value: miniController,
            ),
          ],
          child: _localizedApp(const HomeScreen(storeBuild: true)),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      // 抽屉内启动自动更新与返回小窗续播均不再显示 PRO 徽章
      await tester.scrollUntilVisible(
        find.text('返回小窗续播'),
        200,
        scrollable: find.descendant(
          of: find.byType(Drawer),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: find.byType(Drawer), matching: find.text('PRO')),
        findsNothing,
      );

      final miniTile = find.ancestor(
        of: find.text('返回小窗续播'),
        matching: find.byType(ListTile),
      );
      final miniSwitchFinder = find.descendant(
        of: miniTile,
        matching: find.byType(Switch),
      );
      expect(tester.widget<Switch>(miniSwitchFinder).value, isTrue);

      await tester.tap(miniSwitchFinder);
      await tester.pumpAndSettle();
      expect(miniPlayerOnExit.value, isFalse);
      expect(find.text('XPlayer Pro'), findsNothing);
    },
  );

  testWidgets(
    'GuideStudioScreen runs auto-refresh freely while gating keyword tracking behind Pro',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final store = await _createMockStore('xplayer/test-store-studio');
      final media = _TrackingMediaProvider();
      addTearDown(media.dispose);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ProMembership>.value(value: store),
            ChangeNotifierProvider<MediaProvider>.value(value: media),
          ],
          child: _localizedApp(const GuideStudioScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(media.refreshProgrammesCalls, 1);
      expect(find.text('PRO'), findsOneWidget);

      await tester.tap(find.text('追踪'));
      await tester.pumpAndSettle();
      expect(find.text('查看会员方案'), findsOneWidget);

      await tester.tap(find.text('查看会员方案'));
      await tester.pumpAndSettle();
      expect(find.text('XPlayer Pro'), findsOneWidget);
    },
  );

  testWidgets(
    'IcloudSyncScreen gates cloud snapshot actions behind Pro even for legacy LAN users',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final store = await _createMockStore(
        'xplayer/test-store-icloud-ui',
        legacyLan: true,
      );
      const cloudChannel = MethodChannel('xplayer/test-icloud-ui');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(cloudChannel, (call) async {
        return {
          'supported': true,
          'signedIn': true,
          'simulator': false,
          'meta': {
            'updatedAt': DateTime.utc(2026, 12, 1).millisecondsSinceEpoch,
            'deviceName': 'iPad Pro',
            'playlistsCount': 2,
            'favoritesCount': 3,
            'followedCount': 1,
            'settingsCount': 2,
          },
        };
      });
      final icloud = IcloudSyncController(
        enabled: true,
        client: XPlayerIcloudClient(channel: cloudChannel),
        exportBundle: () async => const ConfigBundle(
          deviceName: 'iPhone',
          playlists: [SyncPlaylist(name: 'Demo', url: 'https://demo/live.m3u')],
        ),
      );
      addTearDown(() {
        icloud.dispose();
        messenger.setMockMethodCallHandler(cloudChannel, null);
      });

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ProMembership>.value(value: store),
            ChangeNotifierProvider<IcloudSyncController>.value(value: icloud),
          ],
          child: _localizedApp(const IcloudSyncScreen()),
        ),
      );
      await tester.pumpAndSettle();

      // 老用户保留局域网同步，但云端配置快照仍需 Pro
      expect(store.canUseLanPro, isTrue);
      expect(store.canUsePro, isFalse);
      expect(find.text('云端配置快照'), findsOneWidget);
      expect(find.text('PRO'), findsNWidgets(4));

      await tester.tap(find.text('立即保存配置快照'));
      await tester.pumpAndSettle();
      expect(find.text('XPlayer Pro'), findsOneWidget);
    },
  );

  testWidgets(
    'RemoteInputScreen gates URL push when locked and unlocks for legacy LAN users',
    (tester) async {
      final tv = RemoteDeviceInfo(
        id: 'tv-1',
        name: '客厅电视',
        host: '192.168.1.20',
        port: 9090,
      );

      // 锁定态：展示 PRO 且点击发送弹出会员页、不发送
      final lockedStore = await _createMockStore('xplayer/test-store-remote-1');
      final lockedRemote = _FakeRemoteProvider(tv);
      addTearDown(lockedRemote.dispose);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ProMembership>.value(value: lockedStore),
            ChangeNotifierProvider<RemoteProvider>.value(value: lockedRemote),
          ],
          child: _localizedApp(const RemoteInputScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PRO'), findsOneWidget);
      await tester.enterText(
        find.byType(TextField),
        'https://example.com/live.m3u',
      );
      await tester.tap(find.text('发送'));
      await tester.pumpAndSettle();
      expect(find.text('XPlayer Pro'), findsOneWidget);
      expect(lockedRemote.sentTexts, isEmpty);

      // 老用户保留态：无 PRO 标签且直接发送成功
      final legacyStore = await _createMockStore(
        'xplayer/test-store-remote-2',
        legacyLan: true,
      );
      final legacyRemote = _FakeRemoteProvider(tv);
      addTearDown(legacyRemote.dispose);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ProMembership>.value(value: legacyStore),
            ChangeNotifierProvider<RemoteProvider>.value(value: legacyRemote),
          ],
          child: _localizedApp(const RemoteInputScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PRO'), findsNothing);
      await tester.enterText(
        find.byType(TextField),
        'https://example.com/live.m3u',
      );
      await tester.tap(find.text('发送'));
      await tester.pumpAndSettle();
      expect(legacyRemote.sentTexts, ['https://example.com/live.m3u']);
    },
  );

  testWidgets(
    'CastDeviceSheet keeps discovery free, gates casting when locked, and unlocks for legacy users',
    (tester) async {
      final device = DlnaDevice(
        udn: 'uuid:living-room-tv',
        friendlyName: '客厅小米电视',
        location: Uri.parse('http://192.168.1.30:49152/desc.xml'),
        controlUrl: Uri.parse('http://192.168.1.30:49152/AVTransport/control'),
      );

      // 锁定态：设备可免费发现，点击投屏弹会员页
      final lockedStore = await _createMockStore('xplayer/test-store-cast-1');
      final lockedCast = _FakeCastProvider([device]);
      addTearDown(lockedCast.dispose);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ProMembership>.value(value: lockedStore),
            ChangeNotifierProvider<CastProvider>.value(value: lockedCast),
          ],
          child: _localizedApp(
            const Scaffold(
              body: CastDeviceSheet(
                url: 'https://example.com/stream.m3u8',
                title: 'CCTV-1',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('客厅小米电视'), findsOneWidget);
      expect(find.text('PRO'), findsNWidgets(2));
      await tester.tap(find.text('客厅小米电视'));
      await tester.pumpAndSettle();
      expect(find.text('XPlayer Pro'), findsOneWidget);
      expect(lockedCast.castedDevices, isEmpty);

      // 老用户保留态：无 PRO 标签且直接投屏
      final legacyStore = await _createMockStore(
        'xplayer/test-store-cast-2',
        legacyLan: true,
      );
      final legacyCast = _FakeCastProvider([device]);
      addTearDown(legacyCast.dispose);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ProMembership>.value(value: legacyStore),
            ChangeNotifierProvider<CastProvider>.value(value: legacyCast),
          ],
          child: _localizedApp(
            const Scaffold(
              body: CastDeviceSheet(
                url: 'https://example.com/stream.m3u8',
                title: 'CCTV-1',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PRO'), findsNothing);
      await tester.tap(find.text('客厅小米电视'));
      await tester.pumpAndSettle();
      expect(legacyCast.castedDevices, [device]);
    },
  );
}
