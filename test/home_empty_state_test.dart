import 'dart:async';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xplayer/data/models/channel_model.dart';
import 'package:xplayer/data/models/playlist_model.dart';
import 'package:xplayer/localization/app_localizations.dart';
import 'package:xplayer/presentation/screens/home.dart';
import 'package:xplayer/presentation/widgets/playlist_dialog.dart';
import 'package:xplayer/providers/global_provider.dart';
import 'package:xplayer/providers/locale_provider.dart';
import 'package:xplayer/providers/media_provider.dart';
import 'package:xplayer/providers/mini_player_controller.dart';
import 'package:xplayer/providers/remote_provider.dart';
import 'package:xplayer/utils/url_utils.dart';
import 'package:xplayer_storekit/xplayer_storekit.dart';

class _FakeEmptyHomeMediaProvider extends MediaProvider {
  List<Playlist> fakePlaylists = [];
  List<Channel> fakeChannels = [];
  int addByUrlCalls = 0;
  String? lastAddedName;
  String? lastAddedUrl;
  int refreshProgrammesCalls = 0;
  Completer<Playlist>? pendingImport;
  Object? importError;
  List<Channel> channelsAfterUpdate = [];

  @override
  List<Playlist> get playlists => fakePlaylists;

  @override
  List<Channel> get channels => fakeChannels;

  @override
  Future<Playlist> addOrGetPlaylistByUrl(String name, String url) async {
    addByUrlCalls++;
    lastAddedName = name;
    lastAddedUrl = url;
    if (importError != null) {
      throw importError!;
    }
    if (pendingImport != null) {
      final created = await pendingImport!.future;
      fakePlaylists = [created];
      notifyListeners();
      return created;
    }
    final created = Playlist(id: 42, name: name, url: url);
    fakePlaylists = [created];
    notifyListeners();
    return created;
  }

  @override
  Future<void> updateCurrentPlaylist(int newId) async {
    fakeChannels = List.of(channelsAfterUpdate);
    notifyListeners();
  }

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

class _StubRemoteProvider extends RemoteProvider {
  @override
  Future<void> startServer({String serviceName = 'XPlayer TV'}) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('extractHttpUrlFromClipboardText', () {
    test('extracts trimmed http and https URLs', () {
      expect(
        extractHttpUrlFromClipboardText('  https://example.com/live.m3u8 \n'),
        'https://example.com/live.m3u8',
      );
      expect(
        extractHttpUrlFromClipboardText('http://192.168.1.5:8080/tv.m3u?k=1'),
        'http://192.168.1.5:8080/tv.m3u?k=1',
      );
    });

    test('extracts URL embedded in prose, brackets, or CJK text', () {
      expect(
        extractHttpUrlFromClipboardText(
          '推荐订阅：<https://xplayer.beejz.com/sample-guide.m3u>，直接可用',
        ),
        'https://xplayer.beejz.com/sample-guide.m3u',
      );
      expect(
        extractHttpUrlFromClipboardText(
          'My list:\n[https://tv.example.org/channels.m3u8?token=abc]',
        ),
        'https://tv.example.org/channels.m3u8?token=abc',
      );
    });

    test('preserves IPv6 literal hosts', () {
      expect(
        extractHttpUrlFromClipboardText(
          'http://[2409:8087::1]:8080/live.m3u8',
        ),
        'http://[2409:8087::1]:8080/live.m3u8',
      );
      expect(
        extractHttpUrlFromClipboardText('http://[2409:8087::1]'),
        'http://[2409:8087::1]',
      );
    });

    test('rejects empty, non-http schemes, and malformed URLs', () {
      expect(extractHttpUrlFromClipboardText(null), isNull);
      expect(extractHttpUrlFromClipboardText('   '), isNull);
      expect(extractHttpUrlFromClipboardText('not a link'), isNull);
      expect(extractHttpUrlFromClipboardText('file:///tmp/demo.m3u'), isNull);
      expect(
        extractHttpUrlFromClipboardText('ftp://example.com/live.m3u'),
        isNull,
      );
      expect(extractHttpUrlFromClipboardText('https://'), isNull);
      expect(extractHttpUrlFromClipboardText('https:///missing-host'), isNull);
    });
  });

  group('suggestPlaylistNameFromUrl', () {
    test('derives meaningful filename stems and decodes percent-encoding', () {
      expect(
        suggestPlaylistNameFromUrl('https://xplayer.beejz.com/sample-guide.m3u'),
        'sample-guide',
      );
      expect(
        suggestPlaylistNameFromUrl(
          'https://example.com/%E5%AE%B6%E5%BA%AD%E7%9B%B4%E6%92%AD.m3u8',
        ),
        '家庭直播',
      );
    });

    test('falls back to host without www for generic filenames or root path', () {
      expect(
        suggestPlaylistNameFromUrl('https://www.myiptv.org/playlist.m3u'),
        'myiptv.org',
      );
      expect(
        suggestPlaylistNameFromUrl('https://tv.example.com/get.php?type=m3u'),
        'tv.example.com',
      );
      expect(
        suggestPlaylistNameFromUrl('https://example.com/'),
        'example.com',
      );
      expect(
        suggestPlaylistNameFromUrl('invalid', fallback: 'Playlist'),
        'Playlist',
      );
    });
  });

  group('HomeScreen empty state', () {
    Future<void> pumpHome(
      WidgetTester tester, {
      required _FakeEmptyHomeMediaProvider media,
      required bool storeBuild,
      Locale locale = const Locale('zh'),
    }) async {
      SharedPreferences.setMockInitialValues({});
      final store = ProMembership(storeBuild: false)..start();
      final localeProvider = LocaleProvider();
      final globalProvider = _StubGlobalProvider();
      final remoteProvider = _StubRemoteProvider();
      final miniController = MiniPlayerController();
      addTearDown(() {
        store.dispose();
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
          child: MaterialApp(
            locale: locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('en'), Locale('zh')],
            navigatorObservers: [BotToastNavigatorObserver()],
            builder: BotToastInit(),
            home: HomeScreen(storeBuild: storeBuild),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'Store Build shows onboarding guidance, Paste M3U URL, and Load Sample Playlist without reading clipboard on init',
      (tester) async {
        final messenger = tester.binding.defaultBinaryMessenger;
        var clipboardReads = 0;
        messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.getData') {
            clipboardReads++;
            return {'text': 'https://example.com/live.m3u'};
          }
          return null;
        });
        addTearDown(() {
          messenger.setMockMethodCallHandler(SystemChannels.platform, null);
        });

        final media = _FakeEmptyHomeMediaProvider();
        addTearDown(media.dispose);

        await pumpHome(
          tester,
          media: media,
          storeBuild: true,
          locale: const Locale('zh'),
        );

        expect(clipboardReads, 0);
        expect(find.text('导入 M3U 播放列表即可开始'), findsOneWidget);
        expect(find.textContaining('不内置电视直播频道'), findsOneWidget);
        expect(find.text('粘贴 M3U 链接导入'), findsOneWidget);
        expect(find.text('加载示例测试源'), findsOneWidget);
        expect(find.textContaining('2 个公开演示流'), findsOneWidget);
        expect(find.text('推荐源'), findsNothing);

        // 校验英文文案同样完整清晰
        await pumpHome(
          tester,
          media: media,
          storeBuild: true,
          locale: const Locale('en'),
        );
        expect(clipboardReads, 0);
        expect(find.text('Import your M3U playlist to get started'), findsOneWidget);
        expect(find.textContaining('no built-in TV channels'), findsOneWidget);
        expect(find.text('Paste M3U URL'), findsOneWidget);
        expect(find.text('Load Sample Playlist'), findsOneWidget);
        expect(find.textContaining('2 open demo streams'), findsOneWidget);
        expect(find.text('Recommended Sources'), findsNothing);
      },
    );

    testWidgets(
      'Non-store build keeps Recommended Sources and hides Load Sample Playlist',
      (tester) async {
        final media = _FakeEmptyHomeMediaProvider();
        addTearDown(media.dispose);

        await pumpHome(tester, media: media, storeBuild: false);

        expect(find.text('推荐源'), findsOneWidget);
        expect(find.text('粘贴 M3U 链接导入'), findsOneWidget);
        expect(find.text('加载示例测试源'), findsNothing);
      },
    );

    testWidgets(
      'Paste M3U URL reads clipboard only on tap and prefills PlaylistDialog',
      (tester) async {
        final messenger = tester.binding.defaultBinaryMessenger;
        var clipboardReads = 0;
        const clipboardText =
            '  https://tv.example.com/my-channels.m3u8?k=1  ';
        messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.getData') {
            clipboardReads++;
            return {'text': clipboardText};
          }
          return null;
        });
        addTearDown(() {
          messenger.setMockMethodCallHandler(SystemChannels.platform, null);
        });

        final media = _FakeEmptyHomeMediaProvider();
        addTearDown(media.dispose);

        await pumpHome(tester, media: media, storeBuild: true);
        expect(clipboardReads, 0);

        await tester.tap(find.text('粘贴 M3U 链接导入'));
        await tester.pumpAndSettle();

        expect(clipboardReads, 1);
        expect(find.byType(PlaylistDialog), findsOneWidget);
        final fields = tester
            .widgetList<TextField>(find.byType(TextField))
            .toList();
        expect(fields.length, 2);
        expect(fields[0].controller!.text, 'my-channels');
        expect(
          fields[1].controller!.text,
          'https://tv.example.com/my-channels.m3u8?k=1',
        );
      },
    );

    testWidgets(
      'Paste M3U URL with invalid clipboard shows localized toast without opening dialog',
      (tester) async {
        final messenger = tester.binding.defaultBinaryMessenger;
        var clipboardReads = 0;
        messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.getData') {
            clipboardReads++;
            return {'text': 'just plain text without url'};
          }
          return null;
        });
        addTearDown(() {
          messenger.setMockMethodCallHandler(SystemChannels.platform, null);
        });

        final media = _FakeEmptyHomeMediaProvider();
        addTearDown(media.dispose);

        await pumpHome(tester, media: media, storeBuild: true);
        await tester.tap(find.text('粘贴 M3U 链接导入'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(clipboardReads, 1);
        expect(find.byType(PlaylistDialog), findsNothing);
        expect(
          find.text('剪贴板中未找到有效链接，请先复制 http/https 开头的 M3U/M3U8 链接'),
          findsOneWidget,
        );
        // 让 BotToast 定时器正常结束，避免测试结束时残留挂起 Timer
        await tester.pump(const Duration(seconds: 3));
      },
    );

    testWidgets(
      'Load Sample Playlist imports sample-guide.m3u, guards double-tap, and refreshes EPG',
      (tester) async {
        final completer = Completer<Playlist>();
        final media = _FakeEmptyHomeMediaProvider()
          ..pendingImport = completer
          ..channelsAfterUpdate = [
            Channel(
              id: 'demo-1',
              name: 'Demo Stream 1',
              source: [
                Source(
                  title: 'Demo Stream 1',
                  link: 'https://xplayer.beejz.com/demo1.m3u8',
                  groupTitle: 'Demo',
                  attributes: const {},
                  duration: -1,
                ),
              ],
            ),
            Channel(
              id: 'demo-2',
              name: 'Demo Stream 2',
              source: [
                Source(
                  title: 'Demo Stream 2',
                  link: 'https://xplayer.beejz.com/demo2.m3u8',
                  groupTitle: 'Demo',
                  attributes: const {},
                  duration: -1,
                ),
              ],
            ),
          ];
        addTearDown(media.dispose);

        await pumpHome(tester, media: media, storeBuild: true);

        await tester.tap(find.text('加载示例测试源'));
        await tester.pump();

        // 导入进行中：展示加载态且二次点击不会重复触发导入
        expect(media.addByUrlCalls, 1);
        expect(media.lastAddedName, 'XPlayer 示例');
        expect(media.lastAddedUrl, kSampleGuidePlaylistUrl);
        expect(find.text('加载中'), findsOneWidget);

        await tester.tap(find.text('加载中'), warnIfMissed: false);
        await tester.pump();
        expect(media.addByUrlCalls, 1);

        completer.complete(
          Playlist(id: 99, name: 'XPlayer 示例', url: kSampleGuidePlaylistUrl),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(media.refreshProgrammesCalls, 1);
        expect(find.byType(HomeEmptyState), findsNothing);
        expect(find.text('demo-1'), findsOneWidget);
        await tester.pump(const Duration(seconds: 3));
      },
    );

    testWidgets(
      'Load Sample Playlist re-enables button and shows error feedback on failure',
      (tester) async {
        final media = _FakeEmptyHomeMediaProvider()
          ..importError = Exception('network offline');
        addTearDown(media.dispose);

        await pumpHome(tester, media: media, storeBuild: true);

        await tester.tap(find.text('加载示例测试源'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(media.addByUrlCalls, 1);
        expect(find.text('加载示例测试源'), findsOneWidget);
        expect(find.textContaining('network offline'), findsOneWidget);
        await tester.pump(const Duration(seconds: 3));
      },
    );
  });
}
