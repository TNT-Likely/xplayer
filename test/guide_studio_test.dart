import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:xplayer/data/models/channel_model.dart';
import 'package:xplayer/data/models/programme_model.dart';
import 'package:xplayer/localization/app_localizations.dart';
import 'package:xplayer/presentation/screens/lan_sync_preview_screen.dart';
import 'package:xplayer/presentation/widgets/channel_filter_dialog.dart';
import 'package:xplayer/providers/media_provider.dart';
import 'package:xplayer/services/guide_catalog.dart';
import 'package:xplayer/services/sync/config_bundle.dart';
import 'package:xplayer_storekit/xplayer_storekit.dart';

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
    'LAN sync preview gates apply behind Pro membership screen when locked',
    (tester) async {
      const channel = MethodChannel('xplayer/test-store-ui');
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
        return {'supported': true, 'active': <String>[], 'legacyLan': false};
      });
      final store = ProMembership(channel: channel);
      await store.refresh();
      addTearDown(() {
        store.dispose();
        messenger.setMockMethodCallHandler(channel, null);
      });

      const bundle = ConfigBundle(
        deviceName: 'Old Phone',
        playlists: [SyncPlaylist(name: 'Demo', url: 'https://demo/live.m3u')],
        localPlaylistsSkipped: 1,
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<ProMembership>.value(
          value: store,
          child: const MaterialApp(
            locale: Locale('zh'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('zh')],
            home: LanSyncPreviewScreen(bundle: bundle),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PRO'), findsOneWidget);
      expect(find.textContaining('file://'), findsOneWidget);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(find.text('XPlayer Pro'), findsOneWidget);
      expect(find.text('iCloud 与局域网跨端同步'), findsOneWidget);
      expect(find.text('返回首页小窗续播'), findsOneWidget);
      expect(find.text('启动时自动更新源与节目单'), findsOneWidget);
      expect(find.text('手机传送长链接'), findsOneWidget);
      expect(find.text('DLNA 投屏与节目追踪'), findsOneWidget);
      expect(find.text('¥30.00'), findsOneWidget);
    },
  );

  testWidgets(
    'AutoRefreshDialog shows switches off and gates enabling behind Pro when locked',
    (tester) async {
      const channel = MethodChannel('xplayer/test-store-autorefresh');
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
        return {'supported': true, 'active': <String>[], 'legacyLan': false};
      });
      final store = ProMembership(channel: channel);
      await store.refresh();
      final media = MediaProvider();
      addTearDown(() {
        store.dispose();
        media.dispose();
        messenger.setMockMethodCallHandler(channel, null);
      });

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ProMembership>.value(value: store),
            ChangeNotifierProvider<MediaProvider>.value(value: media),
          ],
          child: const MaterialApp(
            locale: Locale('zh'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en'), Locale('zh')],
            home: Scaffold(body: AutoRefreshDialog()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final switches = tester
          .widgetList<Switch>(find.byType(Switch))
          .toList();
      expect(switches.length, 2);
      expect(switches.every((s) => s.value == false), isTrue);

      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      expect(find.text('XPlayer Pro'), findsOneWidget);
    },
  );
}
