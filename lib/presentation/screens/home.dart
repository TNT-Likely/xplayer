import 'dart:async';
import 'dart:io';

import 'package:xplayer_storekit/xplayer_storekit.dart';
import 'package:xplayer/presentation/screens/guide_studio.dart';
import 'package:xplayer/presentation/screens/pro_membership.dart';
import 'package:xplayer/utils/url_utils.dart';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart' show openAppSettings;
import 'package:xplayer/data/models/playlist_model.dart';
// 导入 FavoritesRepository
import 'package:xplayer/presentation/screens/playlist.dart';
import 'package:xplayer/presentation/screens/epg_screen.dart';
import 'package:xplayer/presentation/screens/icloud_sync_screen.dart';
import 'package:xplayer/presentation/screens/lan_sync_open_screen.dart';
import 'package:xplayer/presentation/screens/lan_sync_screen.dart';
import 'package:xplayer/presentation/widgets/recent_played_widget.dart';
import 'package:xplayer/presentation/screens/log_center_screen.dart';
import 'package:xplayer/utils/logger_util.dart';
import 'package:xplayer/utils/player_settings.dart';
import 'package:xplayer/services/update_service.dart';
import 'package:xplayer/shared/components/x_base_button.dart';
import 'package:xplayer/presentation/widgets/bg_wrapper.dart';
import 'package:xplayer/presentation/widgets/channel_list_widget.dart';
import 'package:xplayer/presentation/widgets/channel_filter_dialog.dart';
import 'package:xplayer/presentation/widgets/playlist_dialog.dart';
import 'package:xplayer/presentation/widgets/preset_source_dialog.dart';
import 'package:xplayer/presentation/widgets/update_proxy_dialog.dart';
import 'package:xplayer/shared/components/x_text_button.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xplayer/providers/locale_provider.dart';
import 'package:flutter/services.dart';
import 'package:xplayer/shared/components/x_icon_button.dart';
import 'package:xplayer/shared/theme/app_tokens.dart';
import 'package:xplayer/shared/build_flags.dart';
import 'package:xplayer/utils/dialog.dart';
import 'package:xplayer/utils/toast.dart';
import 'package:xplayer/providers/media_provider.dart';
import 'package:provider/provider.dart';
import 'package:xplayer/localization/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:xplayer/providers/remote_provider.dart';
import 'package:xplayer/providers/global_provider.dart';
import 'package:xplayer/providers/mini_player_controller.dart';
import 'package:xplayer/presentation/screens/player.dart';
import 'package:xplayer/presentation/widgets/theme_color_dialog.dart';
import 'package:xplayer/shared/theme/theme_settings.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.storeBuild = kStoreBuild});

  final bool storeBuild;

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _version = 'Loading...';
  bool _importingSample = false;

  @override
  void initState() {
    super.initState();
    _loadVersion();

    // 数据已在启动屏加载，这里只需启动远程输入服务
    final globalProvider = Provider.of<GlobalProvider>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await globalProvider.loadDeviceInfo();
        if (!mounted || globalProvider.isMobile) return;
        await context.read<RemoteProvider>().startServer(serviceName: 'XPlayer TV');
      } catch (_) {}
    });
  }

  Future<void> _loadVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        _version = '${packageInfo.version}+${packageInfo.buildNumber}';
      });
    } catch (e) {
      setState(() {
        _version = 'Unknown';
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final mediaProvider = Provider.of<MediaProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    mediaProvider.setLocalizations(localizations);
  }

  // 添加播放列表弹窗
  void _showAddDialog(BuildContext context, {Playlist? initialPlaylist}) {
    final mediaProvider = Provider.of<MediaProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (BuildContext context2) {
        return PlaylistDialog(
          isNew: true,
          initialPlaylist: initialPlaylist,
          onSuccess: (Playlist playlist) async {
            final id = playlist.id!;

            if (id != -1) {
              showToast(localizations.updatingChannels);
            }

            final prefs = await SharedPreferences.getInstance();
            prefs.setString('lastSelectedPlaylistId', id.toString());

            await mediaProvider.fetchPlaylists();
            await mediaProvider.updateCurrentPlaylist(id);
            hideToast();
          },
        );
      },
    );
  }

  /// 仅在用户显式点击「粘贴 M3U 链接导入」时读取剪贴板，避免 iOS 16+ 无端弹粘贴横幅。
  Future<void> _pasteM3uFromClipboard(BuildContext context) async {
    final localizations = AppLocalizations.of(context)!;
    ClipboardData? data;
    try {
      data = await Clipboard.getData(Clipboard.kTextPlain);
    } catch (_) {
      data = null;
    }
    if (!context.mounted) return;
    final url = extractHttpUrlFromClipboardText(data?.text);
    if (url == null) {
      showToast(localizations.pasteM3uClipboardEmpty);
      return;
    }
    final suggestedName = suggestPlaylistNameFromUrl(
      url,
      fallback: localizations.playlist,
    );
    _showAddDialog(
      context,
      initialPlaylist: Playlist(name: suggestedName, url: url),
    );
  }

  /// 商店包空态一键导入公开演示源（2 个演示流 + 滚动 EPG），内置防双击与状态反馈。
  Future<void> _loadSamplePlaylist(BuildContext context) async {
    if (_importingSample) return;
    final mediaProvider = Provider.of<MediaProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    setState(() => _importingSample = true);
    try {
      showToast(localizations.updatingChannels);
      final playlist = await mediaProvider.addOrGetPlaylistByUrl(
        localizations.emptySamplePlaylistName,
        kSampleGuidePlaylistUrl,
      );
      final id = playlist.id;
      if (id != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('lastSelectedPlaylistId', id.toString());
        await mediaProvider.updateCurrentPlaylist(id);
      }
      hideToast();
      if (mediaProvider.channels.isNotEmpty) {
        unawaited(mediaProvider.refreshProgrammes().catchError((_) {}));
        showToast(localizations.channelsUpdatedSuccessfully);
      } else {
        showToast(localizations.loadingFailed);
      }
    } catch (e, s) {
      hideToast();
      Logger.error('加载示例测试源失败: $e', e, s);
      showToast(localizations.channelsUpdateFailed(e.toString()));
    } finally {
      if (mounted) {
        setState(() => _importingSample = false);
      }
    }
  }

  void _showPresetSources(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const PresetSourceDialog(),
    );
  }

  void _showSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const ChannelSearchDialog(),
    );
  }

  void _showGroupDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const ChannelGroupDialog(),
    );
  }

  /// 「启动时自动更新」弹窗:分别开关 刷新频道 / 刷新节目单。
  void _showAutoRefreshDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const AutoRefreshDialog(),
    );
  }

  void _showSizeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const ChannelSizeDialog(),
    );
  }

  /// 右上角筛选入口图标;[active] 为 true 时右上角叠加一个选中红点。
  Widget _filterIcon(
    BuildContext context, {
    required IconData icon,
    required String tooltip,
    required bool active,
    required VoidCallback onPressed,
  }) {
    final button = XIconButton(
      icon: icon,
      hoverBgOnly: true,
      tooltipMessage: tooltip,
      onPressed: onPressed,
    );
    if (!active) return button;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        Positioned(
          right: 6,
          top: 6,
          child: IgnorePointer(
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: AppTokens.brand,
                shape: BoxShape.circle,
                border: Border.all(
                    color: Colors.black.withOpacity(0.45), width: 1),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showLanguageSwitcher(
    BuildContext context,
    LocaleProvider localeProvider,
  ) {
    List<Map<String, dynamic>> languageItems = [
      {'label': '中文', 'value': 'zh'},
      {'label': 'English', 'value': 'en'},
    ];

    DialogUtils.showOptionsDialog(
      context,
      options: languageItems,
      onOptionSelected: (Map<String, dynamic> selectedOption) {
        final newValue = selectedOption['value'] as String;
        if (newValue == 'zh') {
          localeProvider.setLocale(const Locale('zh', ''));
        } else {
          localeProvider.setLocale(const Locale('en', ''));
        }
      },
      currentId: localeProvider.locale.languageCode,
      title: AppLocalizations.of(context)!.selectLanguage,
      cancelButtonText: AppLocalizations.of(context)!.cancel,
    );
  }

  ChildCallback animeContainer(Widget child) {
    final theme = Theme.of(context);

    return (isFocused) {
      return isFocused
          ? Container(color: theme.primaryColor, child: child)
          : child;
    };
  }

  /// 返回键退出二次确认(App 与 TV 共用系统返回键)。
  /// 抽屉打开时优先关抽屉,不弹退出框。
  Future<bool> _confirmExit(BuildContext context) async {
    final l = AppLocalizations.of(context)!;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTokens.surfacePanel,
        title: Text(l.exitAppTitle,
            style: const TextStyle(color: AppTokens.textPrimary)),
        content: Text(l.exitAppMessage,
            style: const TextStyle(color: AppTokens.textSecondary)),
        actions: [
          XTextButton(
            text: l.cancel,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          XTextButton(
            text: l.exit,
            type: XTextButtonType.danger,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// 抽屉分组标题。
  Widget _drawerSectionHeader(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(
          title.toUpperCase(),
          style: const TextStyle(
              color: Colors.white38,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.0),
        ),
      );

  /// 菜单键:若有小窗续播,回到该频道全屏(复用小窗后端,不重连)。
  /// TV 遥控器够不到悬浮小窗(浮层在路由焦点域之外),用菜单键作为"回到在播"入口;
  /// 返回键则回归本职(退出),不再被拦截。
  void _resumeMini(BuildContext context) {
    final mini = Provider.of<MiniPlayerController>(context, listen: false);
    if (!mini.hasMini) return;
    final ch = mini.channel;
    final favs = mini.favorites;
    if (ch == null) return;
    mini.take();
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PlayerScreen(channel: ch, favoriteChannels: favs),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        // 菜单键 → 回到正在小窗续播的频道(不占用返回键)
        const SingleActivator(LogicalKeyboardKey.contextMenu): () =>
            _resumeMini(context),
      },
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;
          // 抽屉开着先关抽屉
          final scaffold = _scaffoldKey.currentState;
          if (scaffold != null && scaffold.isDrawerOpen) {
            scaffold.closeDrawer();
            return;
          }
          if (await _confirmExit(context)) {
            await SystemNavigator.pop();
          }
        },
        child: _buildHome(context),
      ),
    );
  }

  Widget _buildHome(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;

    return BgWrapper(
      child: Scaffold(
        // 背景由 BgWrapper 统一提供(单层遮罩);此处透明,避免二次叠加导致背景过暗/消失
        backgroundColor: Colors.transparent,
        key: _scaffoldKey,
        appBar: AppBar(
          leading: XIconButton(
            icon: Icons.menu,
            tooltipMessage: MaterialLocalizations.of(context).openAppDrawerTooltip,
            hoverBgOnly: true,
            onPressed: () {
              _scaffoldKey.currentState?.openDrawer();
            },
          ),
          automaticallyImplyLeading: false, // 确保不会添加默认的返回按钮
          title: Consumer<MediaProvider>(
            builder: (context, mediaProvider, _) {
              if (mediaProvider.isTesting) {
                return Text(
                  '${localizations.testing}: ${mediaProvider.testProgressText}',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                );
              }
              return const Text('');
            },
          ),
          elevation: 0, // 移除阴影
          backgroundColor: Colors.transparent, // 使背景透明
          actions: [
            // 搜索 / 分组:独立入口(有频道时才显示;显示大小已移到侧边栏)
            Consumer<MediaProvider>(
              builder: (context, mp, _) {
                if (mp.channels.isEmpty) return const SizedBox.shrink();
                final hasGroups = mp.availableGroups.isNotEmpty;
                final groupActive = mp.selectedGroup != null &&
                    mp.selectedGroup!.isNotEmpty;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _filterIcon(
                      context,
                      icon: Icons.search,
                      tooltip: localizations.search,
                      active: mp.searchQuery.isNotEmpty,
                      onPressed: () => _showSearchDialog(context),
                    ),
                    if (hasGroups)
                      _filterIcon(
                        context,
                        icon: Icons.filter_list,
                        tooltip: localizations.groups,
                        active: groupActive,
                        onPressed: () => _showGroupDialog(context),
                      ),
                    // 测速后才出现:隐藏无法播放的频道(可恢复)
                    if (mp.hasTestResults)
                      _filterIcon(
                        context,
                        icon: Icons.playlist_remove,
                        tooltip: localizations.hideUnplayable,
                        active: mp.hideUnplayable,
                        onPressed: () =>
                            mp.setHideUnplayable(!mp.hideUnplayable),
                      ),
                  ],
                );
              },
            ),
            Consumer<MediaProvider>(
              builder: (context, mediaProvider, _) {
                if (mediaProvider.isTesting) {
                  // 测试中显示取消按钮
                  return XIconButton(
                    icon: Icons.cancel,
                    hoverBgOnly: true,
                    tooltipMessage: localizations.cancel,
                    onPressed: () {
                      mediaProvider.cancelTest();
                      showToast(localizations.testCancelled);
                    },
                  );
                } else {
                  // 未测试显示测试按钮
                  return XIconButton(
                    icon: Icons.speed,
                    hoverBgOnly: true,
                    tooltipMessage: localizations.testChannels,
                    onPressed: () async {
                      try {
                        showToast(localizations.testingChannels);
                        await mediaProvider.testAllChannels();
                        showToast(localizations.testCompleted);
                      } catch (e) {
                        showToast(localizations.testFailed(e.toString()));
                      }
                    },
                  );
                }
              },
            ),
          ],
        ),
        drawer: Drawer(
          backgroundColor: const Color.fromRGBO(34, 34, 34, 1),
          child: SafeArea(
            child: ListView(
              padding: EdgeInsets.zero,
              children: <Widget>[
                // 顶部品牌头:logo + 名称 + 版本
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/images/mini-logo.png',
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'XPlayer',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              _version,
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white24, height: 1),
                if (isAppleMembershipBuild)
                  ListTile(
                    leading: Icon(Icons.workspace_premium_outlined, color: AppTokens.brand),
                    title: const Text('XPlayer Pro', style: TextStyle(color: Colors.white)),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ProMembershipScreen()));
                    },
                  ),
                ListTile(
                  leading: const Icon(Icons.video_library_outlined, color: Colors.white),
                  title: Text(localizations.proStudio, style: const TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const GuideStudioScreen()));
                  },
                ),
                _drawerSectionHeader(localizations.drawerSecSync),
                if (isAppleSyncPlatform)
                  XBaseButton(
                    child: animeContainer(
                      ListTile(
                        leading: const Icon(
                          Icons.cloud_sync_outlined,
                          color: Colors.white,
                        ),
                        title: Text(
                          localizations.icloudSync,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const IcloudSyncScreen(),
                        ),
                      );
                    },
                  ),
                XBaseButton(
                  child: animeContainer(
                    ListTile(
                      leading: const Icon(Icons.devices, color: Colors.white),
                      title: Text(
                        localizations.lanSync,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const LanSyncScreen()),
                    );
                  },
                ),
                XBaseButton(
                  child: animeContainer(
                    ListTile(
                      leading: const Icon(
                        Icons.wifi_tethering,
                        color: Colors.white,
                      ),
                      title: Text(
                        localizations.lanSyncOpen,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const LanSyncOpenScreen(),
                      ),
                    );
                  },
                ),
                Consumer<GlobalProvider>(
                  builder: (context, g, _) {
                    if (g.isTV) return const SizedBox.shrink();
                    return XBaseButton(
                      child: animeContainer(
                        ListTile(
                          leading: const Icon(
                            Icons.phonelink,
                            color: Colors.white,
                          ),
                          title: Text(
                            localizations.remoteInput,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.pushNamed(context, '/remote');
                      },
                    );
                  },
                ),
                _drawerSectionHeader('源与节目单'),
                Consumer<MediaProvider>(
                  builder: (BuildContext context2, mediaProvider, _) {
                    final playlist = [
                      Playlist(name: localizations.favorites, url: '', id: -1),
                      ...mediaProvider.playlists,
                    ];

                    return XBaseButton(
                      child: animeContainer(
                        ListTile(
                          leading: const Icon(
                            Icons.playlist_play,
                            color: Colors.white,
                          ),
                          title: Text(
                            mediaProvider.currentPlaylistId == -1
                                ? localizations.favorites
                                : mediaProvider.currentPlaylist.name,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        DialogUtils.showOptionsDialog(
                          context,
                          options: playlist
                              .map(
                                (playlist) => {
                                  'label': playlist.name,
                                  'value': playlist.id.toString(),
                                },
                              )
                              .toList(),
                          onOptionSelected: (
                            Map<String, dynamic> selectedOption,
                          ) async {
                            final id = selectedOption['value'];
                            if (id != '-1') {
                              showToast(localizations.updatingChannels);
                            }

                            final prefs = await SharedPreferences.getInstance();
                            prefs.setString('lastSelectedPlaylistId', id);

                            await mediaProvider.updateCurrentPlaylist(
                              int.parse(id),
                            );
                          },
                          currentId: mediaProvider.currentPlaylistId.toString(),
                          title: localizations.selectPlaylist,
                          cancelButtonText: localizations.cancel,
                        );
                      },
                    );
                  },
                ),
                XBaseButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PlaylistListScreen(),
                      ),
                    );
                  },
                  child: animeContainer(
                    ListTile(
                      leading: const Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                      ),
                      title: Text(
                        localizations.playlist,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
                XBaseButton(
                  child: animeContainer(
                    ListTile(
                      leading: const Icon(Icons.refresh, color: Colors.white),
                      title: Text(
                        localizations.refreshChannels,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  onPressed: () async {
                    Navigator.of(context).pop();
                    try {
                      showToast(localizations.updatingChannels);
                      final mediaProvider = Provider.of<MediaProvider>(
                        context,
                        listen: false,
                      );
                      await mediaProvider.refreshChannels();
                      showToast(localizations.channelsUpdatedSuccessfully);
                    } catch (e, s) {
                      Logger.error('刷新频道失败: $e', e, s);
                      showToast(
                        localizations.channelsUpdateFailed(e.toString()),
                      );
                    }
                  },
                ),
                XBaseButton(
                  child: animeContainer(
                    ListTile(
                      leading: const Icon(Icons.calendar_view_day,
                          color: Colors.white),
                      title: Text(
                        localizations.epg,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const EpgScreen()),
                    );
                  },
                ),
                XBaseButton(
                  child: animeContainer(
                    ListTile(
                      leading: const Icon(
                        Icons.event_note,
                        color: Colors.white,
                      ),
                      title: Text(
                        localizations.refreshProgrammes,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  onPressed: () async {
                    Navigator.of(context).pop();
                    try {
                      final mediaProvider = Provider.of<MediaProvider>(
                        context,
                        listen: false,
                      );
                      await mediaProvider.refreshProgrammes();
                      showToast(localizations.programmesUpdatedSuccessfully);
                    } catch (e, s) {
                      Logger.error('刷新节目单失败: $e', e, s);
                      showToast(
                        localizations.programmesUpdateFailed(e.toString()),
                      );
                    }
                  },
                ),
                if (!widget.storeBuild)
                XBaseButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _showPresetSources(context);
                  },
                  child: animeContainer(
                    ListTile(
                      leading:
                          const Icon(Icons.recommend, color: Colors.white),
                      title: Text(
                        localizations.recommendedSources,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
                XBaseButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _showAutoRefreshDialog(context);
                  },
                  child: animeContainer(
                    ListTile(
                      leading:
                          const Icon(Icons.autorenew, color: Colors.white),
                      title: Text(
                        localizations.autoRefreshOnLaunch,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
                _drawerSectionHeader('播放'),
                // 渲染模式开关:SurfaceView(platformView)/ 纹理。仅非 Android 显示 ——
                // Android 的清晰度走「播放引擎=原生」(见下),且全局透明下 platformView 会卡;
                // iOS/macOS(avfoundation 支持 platformView)保留此选项。
                if (!Platform.isAndroid)
                  ValueListenableBuilder<bool>(
                    valueListenable: useSurfaceView,
                    builder: (_, surface, __) => ListTile(
                      leading: const Icon(Icons.hd, color: Colors.white),
                      title: Text(
                        '${localizations.renderMode}: ${surface ? "SurfaceView" : "Texture"}',
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        localizations.renderModeHint,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 11),
                      ),
                      trailing: Switch(
                        value: surface,
                        onChanged: (v) => setUseSurfaceView(v),
                      ),
                    ),
                  ),
                // 播放引擎开关:原生(SurfaceView,硬件 VPP)/ video_player。仅 Android。
                if (Platform.isAndroid)
                  ValueListenableBuilder<bool>(
                    valueListenable: useNativeEngine,
                    builder: (_, on, __) => ListTile(
                      leading: const Icon(Icons.memory, color: Colors.white),
                      title: Text(
                        localizations.playerEngine,
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        on
                            ? localizations.playerEngineNative
                            : localizations.playerEngineVideoPlayer,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 11),
                      ),
                      trailing: Switch(
                        value: on,
                        onChanged: (v) => setUseNativeEngine(v),
                      ),
                    ),
                  ),
                // 返回首页小窗续播开关(全平台免费)
                ValueListenableBuilder<bool>(
                  valueListenable: miniPlayerOnExit,
                  builder: (_, on, __) => ListTile(
                    leading: const Icon(
                      Icons.picture_in_picture_alt,
                      color: Colors.white,
                    ),
                    title: Text(
                      localizations.miniPlayerOnExit,
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      localizations.miniPlayerOnExitHint,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                      ),
                    ),
                    trailing: Switch(
                      value: on,
                      onChanged: (v) => setMiniPlayerOnExit(v),
                    ),
                  ),
                ),
                // 回桌面系统画中画开关(仅 Android 手机/平板;TV 无系统 PiP,隐藏)
                if (Platform.isAndroid)
                  Consumer<GlobalProvider>(
                    builder: (context, g, _) {
                      if (g.isTV) return const SizedBox.shrink();
                      return ValueListenableBuilder<bool>(
                        valueListenable: pipOnLeave,
                        builder: (_, on, __) => ListTile(
                          leading: const Icon(Icons.picture_in_picture,
                              color: Colors.white),
                          title: Text(localizations.pipOnLeave,
                              style: const TextStyle(color: Colors.white)),
                          subtitle: Text(
                            localizations.pipOnLeaveHint,
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 11),
                          ),
                          trailing: Switch(
                            value: on,
                            onChanged: (v) => setPipOnLeave(v),
                          ),
                        ),
                      );
                    },
                  ),
                _drawerSectionHeader('界面'),
                XBaseButton(
                  child: animeContainer(
                    ListTile(
                      leading: const Icon(Icons.photo_size_select_large,
                          color: Colors.white),
                      title: Text(
                        localizations.itemSize,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    _showSizeDialog(context);
                  },
                ),
                // 主题强调色:色块 trailing 实时反映当前色
                ValueListenableBuilder<Color>(
                  valueListenable: themeColor,
                  builder: (_, color, __) => XBaseButton(
                    child: animeContainer(
                      ListTile(
                        leading:
                            const Icon(Icons.palette, color: Colors.white),
                        title: Text(
                          localizations.themeColor,
                          style: const TextStyle(color: Colors.white),
                        ),
                        trailing: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      showDialog(
                        context: context,
                        builder: (_) => const ThemeColorDialog(),
                      );
                    },
                  ),
                ),
                // 首页「最近播放」模块显示开关
                ValueListenableBuilder<bool>(
                  valueListenable: showRecentModule,
                  builder: (_, on, __) => ListTile(
                    leading: const Icon(Icons.history, color: Colors.white),
                    title: Text(localizations.showRecentOnHome,
                        style: const TextStyle(color: Colors.white)),
                    trailing: Switch(
                      value: on,
                      onChanged: (v) => setShowRecentModule(v),
                    ),
                  ),
                ),
                // 首页「收藏」行显示开关
                ValueListenableBuilder<bool>(
                  valueListenable: showFavoritesRow,
                  builder: (_, on, __) => ListTile(
                    leading: const Icon(Icons.favorite, color: Colors.white),
                    title: Text(localizations.showFavoritesOnHome,
                        style: const TextStyle(color: Colors.white)),
                    trailing: Switch(
                      value: on,
                      onChanged: (v) => setShowFavoritesRow(v),
                    ),
                  ),
                ),
                XBaseButton(
                  child: animeContainer(
                    ListTile(
                      leading: const Icon(Icons.language, color: Colors.white),
                      title: Text(
                        Localizations.localeOf(context).languageCode == 'zh'
                            ? '中文'
                            : 'English',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  onPressed: () async {
                    Navigator.of(context).pop();
                    if (Platform.isIOS) {
                      await openAppSettings();
                    } else {
                      _showLanguageSwitcher(context, localeProvider);
                    }
                  },
                ),
                _drawerSectionHeader('诊断与系统'),
                XBaseButton(
                  child: animeContainer(
                    ListTile(
                      leading:
                          const Icon(Icons.bug_report, color: Colors.white),
                      title: Text(AppLocalizations.of(context)!.diagLog,
                          style: const TextStyle(color: Colors.white)),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const LogCenterScreen()),
                    );
                  },
                ),
                // 应用商店包(App Store / Mac App Store / Play)不允许应用自更新,
                // 隐藏「检查更新」入口(Guideline 2.4.5)。侧载包(GitHub)保留。
                if (!widget.storeBuild)
                  XBaseButton(
                    child: animeContainer(
                      ListTile(
                        leading: const Icon(Icons.system_update,
                            color: Colors.white),
                        title: Text(
                          localizations.checkUpdate,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                    onPressed: () async {
                      Navigator.of(context).pop();
                      await UpdateService.checkUpdateWithUI(context);
                    },
                  ),
                XBaseButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    showDialog(
                      context: context,
                      builder: (_) => const UpdateProxyDialog(),
                    );
                  },
                  child: animeContainer(
                    ListTile(
                      leading: const Icon(Icons.settings_ethernet,
                          color: Colors.white),
                      title: Text(
                        localizations.updateProxy,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
                _drawerSectionHeader('关于'),
                XBaseButton(
                  child: animeContainer(
                    ListTile(
                      leading: const FaIcon(FontAwesomeIcons.github,
                          color: Colors.white),
                      title: Text(
                        'Github',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  onPressed: () async {
                    const url = 'https://github.com/TNT-Likely/xplayer';
                    // TV 无浏览器,launch 无效 → 弹窗显示地址供手机/电脑访问;其余打开浏览器。
                    final isTV =
                        Provider.of<GlobalProvider>(context, listen: false).isTV;
                    if (isTV) {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          backgroundColor: AppTokens.surfacePanel,
                          title: const Text('Github',
                              style: TextStyle(color: AppTokens.textPrimary)),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                localizations.githubTvHint,
                                style: const TextStyle(
                                    color: AppTokens.textSecondary),
                              ),
                              const SizedBox(height: 16),
                              // 二维码:手机扫码直达;白底保证暗色弹窗下可识别
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: QrImageView(
                                  data: url,
                                  version: QrVersions.auto,
                                  size: 200,
                                  backgroundColor: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const SelectableText(
                                url,
                                style: TextStyle(
                                    color: AppTokens.textPrimary,
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                          actions: [
                            XTextButton(
                              text: localizations.cancel,
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                      );
                    } else {
                      await launch(url);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        body: Stack(
          children: [
            Consumer<MediaProvider>(
              builder: (context, mediaProvider, _) {
                if (mediaProvider.playlists.isEmpty) {
                  return HomeEmptyState(
                    storeBuild: widget.storeBuild,
                    showCloudSync: isAppleSyncPlatform,
                    importingSample: _importingSample,
                    onAddPlaylist: () => _showAddDialog(context),
                    onPasteM3uUrl: () => _pasteM3uFromClipboard(context),
                    onLoadSamplePlaylist: () => _loadSamplePlaylist(context),
                    onRecommendedSources: () => _showPresetSources(context),
                    onOpenCloudSync: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const IcloudSyncScreen(),
                        ),
                      );
                    },
                  );
                } else if (mediaProvider.channels.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.search_off,
                          color: Colors.white,
                          size: 60,
                        ),
                        Text(
                          localizations.noChannelsFound,
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 16.0),
                        SizedBox(
                          width: 200,
                          child: XTextButton(
                            text: localizations.refreshChannels,
                            type: XTextButtonType.primary,
                            onPressed: () async {
                              try {
                                showToast(localizations.updatingChannels);
                                await mediaProvider.refreshChannels();
                                showToast(
                                    localizations.channelsUpdatedSuccessfully);
                              } catch (e, s) {
                                Logger.error('刷新频道失败: $e', e, s);
                                showToast(localizations
                                    .channelsUpdateFailed(e.toString()));
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                } else {
                  final filtered = mediaProvider.filteredChannels;
                  if (filtered.isEmpty) {
                    // 搜索/分组无结果(原始频道非空)
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.search_off,
                              color: Colors.white, size: 60),
                          Text(
                            localizations.noChannelsFound,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const RecentPlayedWidget(),
                      const FavoritesRowWidget(),
                      const AllChannelsHeader(),
                      Expanded(
                        child: ChannelListWidget(
                          channels: filtered,
                          favoriteChannels: mediaProvider.favoriteChannels,
                          sizeLevel: mediaProvider.gridSizeLevel,
                          onChannelUpdated: () async {
                            try {
                              final mp = Provider.of<MediaProvider>(
                                context,
                                listen: false,
                              );
                              await mp.refreshChannels();
                              showToast(
                                  localizations.channelsUpdatedSuccessfully);
                            } catch (e, s) {
                              Logger.error('刷新频道失败: $e', e, s);
                              showToast(localizations
                                  .channelsUpdateFailed(e.toString()));
                            }
                          },
                        ),
                      ),
                    ],
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// 首页无播放列表时的首启空态引导：明确「纯净 M3U 播放器」预期、显式粘贴导入、
/// 商店包一键体验示例测试源，以及非商店包推荐源与跨设备云端快照入口。
class HomeEmptyState extends StatelessWidget {
  const HomeEmptyState({
    super.key,
    required this.storeBuild,
    required this.showCloudSync,
    required this.importingSample,
    required this.onAddPlaylist,
    required this.onPasteM3uUrl,
    required this.onLoadSamplePlaylist,
    required this.onRecommendedSources,
    required this.onOpenCloudSync,
  });

  final bool storeBuild;
  final bool showCloudSync;
  final bool importingSample;
  final VoidCallback onAddPlaylist;
  final VoidCallback onPasteM3uUrl;
  final VoidCallback onLoadSamplePlaylist;
  final VoidCallback onRecommendedSources;
  final VoidCallback onOpenCloudSync;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.42),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppTokens.brand.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppTokens.brand.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Icon(
                      Icons.live_tv_rounded,
                      color: AppTokens.brand,
                      size: 28,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  localizations.emptyStateTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.textPrimary,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  localizations.emptyStateGuidance,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.48,
                    color: AppTokens.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onAddPlaylist,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTokens.brand,
                    foregroundColor: const Color(0xFF002417),
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: Text(
                    localizations.addPlaylist,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: onPasteM3uUrl,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: AppTokens.brand.withValues(alpha: 0.10),
                    side: BorderSide(
                      color: AppTokens.brand.withValues(alpha: 0.60),
                    ),
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.content_paste_go_rounded, size: 19),
                  label: Text(
                    localizations.pasteM3uUrl,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (storeBuild) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        OutlinedButton.icon(
                          onPressed: importingSample
                              ? null
                              : onLoadSamplePlaylist,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            disabledForegroundColor: Colors.white54,
                            side: const BorderSide(color: Colors.white30),
                            minimumSize: const Size.fromHeight(42),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: importingSample
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.play_circle_outline_rounded,
                                  size: 19,
                                ),
                          label: Text(
                            importingSample
                                ? localizations.loading
                                : localizations.loadSamplePlaylist,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          localizations.loadSamplePlaylistHint,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: AppTokens.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: XTextButton(
                      text: localizations.recommendedSources,
                      size: XTextButtonSize.large,
                      type: XTextButtonType.primary,
                      onPressed: onRecommendedSources,
                    ),
                  ),
                ],
                if (showCloudSync) ...[
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton.icon(
                      onPressed: onOpenCloudSync,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white70,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                      ),
                      icon: const Icon(Icons.cloud_sync_outlined, size: 18),
                      label: Text(localizations.icloudSync),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
