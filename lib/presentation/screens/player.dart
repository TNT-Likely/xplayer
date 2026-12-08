import 'dart:io';
import 'package:flutter/foundation.dart' show kDebugMode;

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:xplayer/presentation/widgets/bg_wrapper.dart';
import 'package:flutter/services.dart';
import 'package:xplayer/data/models/channel_model.dart';
import 'package:xplayer/data/models/programme_model.dart';
import 'package:xplayer/presentation/widgets/player_actions_widget.dart';
import 'package:xplayer/presentation/widgets/player_dialogs.dart';
import 'package:xplayer/presentation/widgets/operation_hint_dialog.dart';
import 'package:xplayer/shared/components/x_text_button.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xplayer/providers/media_provider.dart';
import 'package:xplayer/providers/global_provider.dart';
import 'package:xplayer/utils/logger_util.dart';
import 'package:xplayer/utils/hls_probe.dart';
import 'package:xplayer/services/player/stall_detector.dart';
import 'package:xplayer/services/sleep_timer.dart';
import 'package:xplayer/providers/mini_player_controller.dart';
import 'package:xplayer/presentation/widgets/cast_device_sheet.dart';
import 'package:xplayer_storekit/xplayer_storekit.dart';
import 'package:xplayer/utils/playlist_util.dart';
import 'package:xplayer/utils/toast.dart';
import 'package:xplayer/services/log_store.dart';
import 'package:xplayer/services/player/x_player_backend.dart';
import 'package:xplayer/services/player/video_player_backend.dart';
import 'package:xplayer/services/player/native_player_backend.dart';
import 'package:xplayer/services/player/player_backend_selector.dart';
import 'package:xplayer/services/player/player_backend_factory.dart';
import 'package:xplayer_player/xplayer_player.dart'
    show MediaKitBackend, PlaybackSource;
import 'package:xplayer/utils/player_settings.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'package:xplayer/localization/app_localizations.dart';

enum PlayState { idle, loading, playing, paused, buffering, failed, retrying }

class PlayerScreen extends StatefulWidget {
  final Channel channel;
  final List<Channel> favoriteChannels;

  const PlayerScreen(
      {Key? key, required this.channel, required this.favoriteChannels})
      : super(key: key);

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen>
    with WidgetsBindingObserver {
  late XPlayerBackend _backend;
  bool _hasBackend = false; // _backend 是否已赋值(首次加载前为 false,避免对 late 字段读前初始化)
  bool _controlsVisible = false;
  final FocusNode _focusNode = FocusNode();
  late Channel _channel;
  late int _currentIndex;
  late List<Channel> _channels;
  late String _sourceLink;
  Timer? autoCloseTimer;
  int _retryTimes = 0;
  int _bufferingRetryTimes = 0;
  Timer? _bufferingTimer;
  Timer? _stableTimer; // 持续稳定播放判定:连续稳定 N 秒才重置重试计数(防直播抖动流击穿重试上限)
  Timer? _bufShowTimer; // 缓冲遮罩“显示防抖”:缓冲持续 ≥1s 才显示,过滤边缘带宽的高频微卡闪烁
  Timer? _bufHideTimer; // 缓冲遮罩“隐藏防抖”:恢复后 ~0.8s 才撤,避免刚恢复又卡的 show/hide 抖动
  // 静默卡死看门狗:状态“在播”但位置 6s 纹丝不动(READY 卡死,不缓冲不报错)→ 重连。
  // 这是错误重试/长缓冲重连之外的第三种故障形态,ExoPlayer 自身不会上报。
  // 6s 阈值:实测正常播放位置每 ≤4s 必有一次向前进展,6s 有余量;越短恢复越快。
  final StallDetector _stallDetector =
      StallDetector(threshold: const Duration(seconds: 6));
  // 帧推进看门狗:位置在走(音频时钟活着)但画面帧 15s 不推进 = 视频管线死。仅对有视频轨的流生效。
  final StallDetector _frameStallDetector =
      StallDetector(threshold: const Duration(seconds: 15));
  Timer? _stallCheckTimer; // 每 2s 采样一次位置/帧推进
  // 位置能否当进展判据(见 positionIsProgressSignal)。iOS/macOS 的 AVPlayer 对
  // HLS 直播位置不推进(真机实测恒为 1ms),位置停滞看门狗连同它的 3s 反馈遮罩
  // 必须整体让开 —— 否则正常播放每 6s 被误判卡死一次,无限重连。
  bool get _posIsProgress =>
      positionIsProgressSignal(
        isAndroid: Platform.isAndroid,
        isCompatibilityBackend: _hasBackend && _backend is MediaKitBackend,
      );
  int _stallRetryTimes = 0;
  // 用户暂停意图:看门狗只信它,不信 ExoPlayer 的 isPlaying/isBuffering 标志——
  // 卡死时标志会“说谎”(如卡成假 paused),按标志豁免就会漏检(2.5.11 的教训)。
  bool _pauseIntended = false;
  Timer? _retryTimer; // 失败后延迟重载的定时器(切台/卸载时需取消,否则会回头再重载一次)
  int _loadToken = 0; // 每次加载的代号:被新加载取代后,旧加载的异步回调据此丢弃
  bool _isHandlingBuffering = false;
  bool _isHandlingError = false;
  PlaybackPlan? _playbackPlan;
  Future<void> _pendingRelease = Future.value();
  bool _handedOff = false; // 已把 backend 交接给小窗(dispose 时不销毁)
  bool _inPip = false; // 当前处于系统画中画(Android)
  bool _isTv = false; // TV 不启用系统画中画(系统无 PiP,且用遥控器)
  bool _wakelockOn = false; // 播放中保持屏幕常亮(防 TV 屏保/息屏)
  bool _resumeAfterBg = false; // 切后台前在播 → 回前台自动恢复
  // 切台信息浮层(OSD)+ 数字键选台
  bool _zapOsdVisible = false;
  Timer? _zapOsdTimer;
  String _numberInput = '';
  Timer? _numberTimer;
  static const _pipChannel = MethodChannel('native_pip');
  // 信息面板:TV 遥控器上下键滚动(SingleChildScrollView 默认不响应方向键)
  final ScrollController _infoScroll = ScrollController();
  final FocusNode _infoFocus = FocusNode(debugLabel: 'streamInfo');

  PlayState _playState = PlayState.idle;

  // 信息浮层
  Map<String, dynamic> _streamInfo = {}; // 探流结果(结构化:视频/音频编码、解码器、码率…)
  int? _ttffMs; // 首帧耗时
  DateTime? _loadStartedAt;
  List<AudioTrack> _audioTracks = []; // 当前流可选音轨
  HlsProbeResult? _hlsProbe; // HLS 码率变体探测结果
  String? _hlsProbedLink; // 已探测过的地址(切源后重探)
  bool _hlsProbing = false;
  String? _qualityOverrideUrl; // 用户选定的画质变体地址;null = 自动(播 master 走 ABR)

  /// 实际播放地址:选定画质时播该变体,否则播原始源(master/直链)
  String get _playUrl => _qualityOverrideUrl ?? _sourceLink;

  PlaybackSource get _playSource {
    final matches = _channel.source.where((s) => s.link == _sourceLink);
    final source = PlaybackSource.parse(
      _sourceLink,
      attributes: matches.isEmpty ? const {} : matches.first.attributes,
    );
    return _qualityOverrideUrl == null
        ? source
        : source.withUrl(_qualityOverrideUrl!);
  }

  PlaybackPlatform get _playbackPlatform => Platform.isAndroid
        ? PlaybackPlatform.android
        : Platform.isIOS
        ? PlaybackPlatform.ios
        : Platform.isMacOS
        ? PlaybackPlatform.macos
        : Platform.isWindows
        ? PlaybackPlatform.windows
        : PlaybackPlatform.linux;

  PlaybackPlan _newPlaybackPlan() => PlaybackPlan(
    platform: _playbackPlatform,
    source: _playSource,
    nativeEnabled: useNativeEngine.value,
  );

  /// 当前流是否有多档画质可选
  bool get _hasQualityOptions =>
      (_hlsProbe?.isMaster ?? false) && (_hlsProbe!.variants.length > 1);

  List<Programme> get programmes {
    final mediaProvider = Provider.of<MediaProvider>(context, listen: false);

    final programmes =
        PlaylistUtil.findProgramme(mediaProvider.programmes, _channel.id);

    return programmes;
  }

  (int currentIndex, Programme? currentProgramme, Programme? nextProgramme)
      get programmeInfo {
    final mediaProvider = Provider.of<MediaProvider>(context, listen: false);

    final info = PlaylistUtil.findCurrentAndNextProgramme(
        mediaProvider.programmes, _channel.id);

    return info;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final mediaProvider = Provider.of<MediaProvider>(context, listen: false);
    _isTv = Provider.of<GlobalProvider>(context, listen: false).isTV;

    _channel = widget.channel;
    _sourceLink = _resolveSourceLink(widget.channel);
    _currentIndex = mediaProvider.channels.indexOf(_channel);
    _channels = mediaProvider.channels;

    final mini = Provider.of<MiniPlayerController>(context, listen: false);
    if (mini.backend != null && mini.channel?.id == _channel.id) {
      // 从小窗展开:取回正在播的 backend,不重连
      _backend = mini.take()!;
      _playbackPlan = _newPlaybackPlan();
      final kind = _backend is NativePlayerBackend ? PlayerBackendKind.native
          : _backend is MediaKitBackend
              ? ((_backend as MediaKitBackend).softwareDecoding
                  ? PlayerBackendKind.mediaKitSoftware : PlayerBackendKind.mediaKit)
              : PlayerBackendKind.videoPlayer;
      while (_playbackPlan!.current != kind && _playbackPlan!.advance()) {}
      _hasBackend = true;
      _backend.notifier.addListener(_listenToVideoController);
      _backend.diagnostics?.addListener(_onBackendDiag);
      _playState = PlayState.playing;
      _pauseIntended = false;
      _backend.play(); // 取回时确保在播(小窗可能因切后台被暂停过)
      _updateWakelock(true); // 从小窗取回已在播 → 直接保持常亮(监听器不会补发)
      WidgetsBinding.instance.addPostFrameCallback((_) => _setSurfaceFullscreen());
    } else {
      // 已有小窗但要播放别的频道 → 先关掉旧小窗(否则与新后端争抢同一原生引擎 → 黑屏)
      if (mini.hasMini) _pendingRelease = mini.close();
      _initializePlayer();
    }
    // 静默卡死看门狗:周期采样位置推进(逻辑见 _onStallTick / StallDetector)
    _stallCheckTimer =
        Timer.periodic(const Duration(seconds: 2), _onStallTick);
    _focusNode.requestFocus();

    // Android 系统画中画:监听原生 PiP 模式变化 → 进 PiP 时收起操作栏。
    if (Platform.isAndroid) {
      _pipChannel.setMethodCallHandler((call) async {
        if (call.method == 'pipModeChanged') {
          _inPip = call.arguments == true;
          if (_inPip && _controlsVisible && mounted) {
            Navigator.of(context).pop(); // 收起 showGeneralDialog 的操作栏
          }
        }
        return null;
      });
    }

    // 手机随设备方向自动旋转(交还系统,跟随传感器),无需手动按钮。
    SystemChrome.setPreferredOrientations(const []);

    // 渲染模式改变(侧边栏或诊断面板切换)→ 按新模式重建播放器,支持实时 A/B
    useSurfaceView.addListener(_onRenderModeChanged);
    // 播放引擎开关改变 → 同样按新设置重建(并复位强制降级,见 _onRenderModeChanged)
    useNativeEngine.addListener(_onRenderModeChanged);

    // 首次进入播放页弹一次操作引导(看过后不再弹,可从控制条「帮助」再看)
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _maybeShowOperationHint());
  }

  Future<void> _maybeShowOperationHint() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('player_hint_seen') ?? false) return;
    if (!mounted) return;
    await OperationHintDialog.show(context);
    await prefs.setBool('player_hint_seen', true);
    if (mounted) _focusNode.requestFocus(); // 关闭引导后把焦点还给播放器
  }

  @override
  void didUpdateWidget(PlayerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.channel.id != oldWidget.channel.id) {
      _initializePlayer();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (!_hasBackend || _handedOff) return;
    if (state == AppLifecycleState.resumed) {
      if (_resumeAfterBg) {
        _resumeAfterBg = false;
        _pauseIntended = false;
        _backend.play();
      }
    } else if (pausePlaybackWhenHidden(_playbackPlatform) &&
        (state == AppLifecycleState.paused || state == AppLifecycleState.hidden)) {
      // 切后台(如 TV 按 HOME 退桌面)→ 暂停,避免退到后台还在出声;回前台再恢复。
      if (_backend.notifier.value.isPlaying) {
        _resumeAfterBg = true;
        _pauseIntended = true; // 切后台的暂停是有意的,回前台恢复时清除
        _backend.pause();
      }
    }
  }

  @override
  void dispose() {
    ++_loadToken;
    _retryTimer?.cancel();
    _bufferingTimer?.cancel();
    _stableTimer?.cancel();
    _bufShowTimer?.cancel();
    _bufHideTimer?.cancel();
    _stallCheckTimer?.cancel();
    autoCloseTimer?.cancel();
    _zapOsdTimer?.cancel();
    _numberTimer?.cancel();
    if (_hasBackend) {
      _backend.notifier.removeListener(_listenToVideoController);
      _backend.diagnostics?.removeListener(_onBackendDiag);
    }
    useSurfaceView.removeListener(_onRenderModeChanged);
    useNativeEngine.removeListener(_onRenderModeChanged);
    WidgetsBinding.instance.removeObserver(this);
    _focusNode.dispose();
    _infoScroll.dispose();
    _infoFocus.dispose();
    FocusManager.instance.removeListener(_resetAutoCloseOnFocus);
    if (_wakelockOn) WakelockPlus.disable(); // 离开播放页 → 解除常亮
    _wakelockOn = false;
    if (Platform.isAndroid) {
      _setPipEligible(false); // 离开播放页 → 不再允许进 PiP
      _pipChannel.setMethodCallHandler(null);
    }
    if (!_handedOff && _hasBackend) {
      // 未交接给小窗 → 正常销毁;已交接则由 MiniPlayerController 持有,不销毁
      unawaited(_releaseBackend(_backend));
    }
    // 离开播放页恢复自动旋转,避免播放页设的朝向锁定带到其它页面
    SystemChrome.setPreferredOrientations(const []);
    super.dispose();
  }

  void _onRenderModeChanged() {
    if (mounted) _initializePlayer();
  }

  XPlayerBackend _createBackend() {
    _playbackPlan ??= _newPlaybackPlan();
    return createPlayerBackend(_playbackPlan!.current);
  }

  Future<void> _releaseBackend(XPlayerBackend backend) async {
    try {
      await backend.pause();
    } catch (_) {}
    try {
      await backend.dispose();
    } catch (_) {}
  }

  Future<void> _initializePlayer({bool fresh = true}) async {
    // 本次加载代号:期间若又触发新加载/切台,旧加载的异步回调据此丢弃,避免互相打架
    final token = ++_loadToken;
    // 取消上一轮尚未触发的重试/缓冲定时器,否则切台后会被旧定时器再重载一次
    _retryTimer?.cancel();
    _bufferingTimer?.cancel();
    _stableTimer?.cancel();
    _stableTimer = null;
    _bufShowTimer?.cancel();
    _bufShowTimer = null;
    _bufHideTimer?.cancel();
    _bufHideTimer = null;
    _stallDetector.reset(); // 新会话重新建立位置基线,不残留旧计时
    _frameStallDetector.reset();
    _pauseIntended = false; // 加载即意图播放(初始化成功后会立即 play)
    _isHandlingBuffering = false;
    _loadStartedAt = DateTime.now();

    if (fresh) {
      // 用户主动加载(首次/切台/换源/手动重试):重置重试计数
      _retryTimes = 0;
      _bufferingRetryTimes = 0;
      _stallRetryTimes = 0;
      _playbackPlan = null;
    }
    _isHandlingError = false; // 新一轮加载,允许下次错误被处理

    if (_hasBackend) {
      final previous = _backend;
      _hasBackend = false;
      previous.notifier.removeListener(_listenToVideoController);
      previous.diagnostics?.removeListener(_onBackendDiag);
      _pendingRelease = _releaseBackend(previous);
    }
    setState(() => _playState = PlayState.loading);
    // Rapid channel changes must await the same teardown before creating a
    // new engine, particularly Android's shared MethodChannel/SurfaceView.
    await _pendingRelease;

    // dispose 是异步的,其间若又触发了新加载或页面已卸载,则放弃本次
    if (token != _loadToken || !mounted) return;

    setState(() {
      // 更新初始化时的状态为 loading
      _playState = PlayState.loading;
      _streamInfo = {}; // 重置探流信息,避免切台/换源残留上一条流的数据
    });

    // 打印本次播放地址:直接进控制台(flutter logs / adb logcat 立见),
    // 同时推到诊断中心「ExoPlayer 应用内日志」(电视也能看)。
    // 播放地址 + 设备端探流(各轨道真实编码)写入日志中心
    LogStore.instance.i('player', '▶ 播放: $_playUrl');

    try {
      final backend = _backend = _createBackend();
      _hasBackend = true;
      // 登记到小窗控制器(全屏态),供返回时交接续播
      Provider.of<MiniPlayerController>(context, listen: false)
          .attachFullscreen(_backend, _channel, widget.favoriteChannels);

      _backend.notifier.addListener(_listenToVideoController);
      _backend.diagnostics?.addListener(_onBackendDiag);

      final source = _playSource;
      LogStore.instance.i(
        'player',
        '播放内核: ${_playbackPlan!.current.name}, 格式: ${source.format.name}',
      );
      await backend
          .initialize(_playUrl, headers: source.headers)
          .timeout(const Duration(seconds: 22));
      if (token != _loadToken || !mounted) return; // 已被新加载取代,丢弃
      await backend.play();
      if (token != _loadToken || !mounted) return;
      // 播放准备完成后再补画质信息,避免初始连接时多个探测器争抢同一个源。
      _maybeProbeHls();
      if (backend.diagnostics == null) {
        const MethodChannel('diag/logcat')
            .invokeMethod<Map>('probeStream', {'url': _playUrl}).then((m) {
          if (m != null && mounted && token == _loadToken) {
            final info = Map<String, dynamic>.from(m);
            // 原生引擎的 Format 回调(diag)是 HLS 的权威来源,优先;probeStream 仅填补空缺。
            setState(() => _streamInfo = {...info, ..._streamInfo});
            LogStore.instance.i('probe', '🎵 流信息: $info');
          }
        }).catchError((_) => null);
      }
      setState(() {
        // 初始化成功后更新状态为 playing
        _playState = PlayState.playing;
        _ttffMs = _loadStartedAt != null
            ? DateTime.now().difference(_loadStartedAt!).inMilliseconds
            : null;
      });
      _listenToVideoController();
      _setPipEligible(true); // 播放中 → 允许回桌面进 PiP(Android+开关)
      // 记录最近播放(失败不记录)
      if (mounted) {
        Provider.of<MediaProvider>(context, listen: false).addRecent(_channel);
      }
      // 拉取音轨(多音轨才会显示音轨按钮)
      _backend.getAudioTracks().then((t) {
        if (token == _loadToken && mounted) setState(() => _audioTracks = t);
      }).catchError((_) {});
    } catch (e) {
      if (token != _loadToken || !mounted) return; // 已被新加载取代,丢弃
      Logger.warning('播放器初始化失败(将重试): $e');
      if (!_isHandlingError) {
        _isHandlingError = true;
        _handleLoadError(errorDescription: '$e');
      }
    }
  }

  /// 加载/播放错误统一处理:[_retryTimes] 上限内重载,超限停在失败页。
  /// 关键:重试不重置计数(成功初始化但播放失败的源不会无限循环),
  /// 因此最终一定能到失败页,而不是一直"加载中"。
  void _handleLoadError({String? errorDescription}) {
    if (!mounted) return;
    // Initialization and runtime errors share this path. Never retry the
    // same incompatible decoder three times before trying another engine.
    if (_playbackPlan?.advance(errorDescription: errorDescription) ?? false) {
      LogStore.instance.w('player', '切换播放内核: ${_playbackPlan!.current.name}');
      setState(() => _playState = PlayState.retrying);
      _retryTimer?.cancel();
      _retryTimer = Timer(Duration.zero, () {
        if (mounted) _initializePlayer(fresh: false);
      });
      return;
    }
    if (_retryTimes < 3) {
      _retryTimes += 1;
      setState(() {
        _playState = PlayState.retrying;
      });
      _retryTimer?.cancel();
      _retryTimer = Timer(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        _initializePlayer(fresh: false);
      });
    } else {
      Logger.error('播放视频失败(重试 $_retryTimes 次仍失败): ${_channel.name} | $_sourceLink');
      setState(() {
        _playState = PlayState.failed;
      });
    }
  }

  /// 静默卡死看门狗(每 2s 采样):状态“在播”(READY、不缓冲、无错误)但位置
  /// 连续 6s 纹丝不动 → 播放时钟停走(解码器/音频渲染器卡死),ExoPlayer 不会
  /// 自己上报 —— 错误重试与长缓冲重连都探测不到,只能靠位置推进判定。
  /// 处置与切台同款:全量重连(上限 3 次,12s 稳定播放后配额恢复,超限停失败页)。
  void _onStallTick(Timer _) {
    if (!mounted || !_hasBackend || _handedOff) return;
    // 加载/重试/失败页阶段不采样(位置不动是预期)
    if (_playState == PlayState.loading ||
        _playState == PlayState.retrying ||
        _playState == PlayState.failed) {
      return;
    }
    final v = _backend.notifier.value;
    // 诊断探针(仅 debug 构建打 logcat):看门狗每次采样看到的 Dart 侧状态。
    // 与原生层 XPlayerEngine 探针对照,可定位事件通道断流/标志谎报等形态。
    if (kDebugMode) {
      debugPrint('[stalltick] pos=${v.position.inMilliseconds}ms '
          'frames=${(_backend.diagnostics?.value['renderedFrames'] as num?)?.toInt()} '
          'init=${v.isInitialized} playing=${v.isPlaying} buffering=${v.isBuffering} '
          'err=${v.hasError} state=$_playState intent=${_pauseIntended ? "paused" : "play"} '
          'posSignal=$_posIsProgress');
    }
    // 关键一:不再因缓冲让位/重置计时!实测卡死形态会每十几秒闪断一次缓冲
    // (单采样周期,<15s,长缓冲看门狗接不住),若在此 reset 检测器,15s 帧计时
    // 反复被闪断清零,触发被拖到 30s+ 甚至永不触发(2.5.12 实测拖了 33s)。
    // 持续性的真缓冲由 15s 长缓冲看门狗接走并重建播放器,不会双重重连。
    // 关键二:eligible 只看用户意图(_pauseIntended)与硬条件(已初始化/无错误),
    // 不看 isPlaying/isBuffering —— 卡死时 ExoPlayer 的状态标志会说谎。
    final eligible = v.isInitialized && !v.hasError && !_pauseIntended &&
        (_backend is! MediaKitBackend || (v.isPlaying && !v.isBuffering));
    final now = DateTime.now();
    // 检测 1:播放位置 6s 纹丝不动(时钟停走/假暂停/管线卡死)
    // 原生 ExoPlayer 与 libmpv 使用位置推进;AVPlayer 上位置恒定是常态,
    // 判了就是把正常直播当卡死。
    final posStalled = _posIsProgress &&
        _stallDetector.sample(
            eligible: eligible, position: v.position, now: now);
    // 检测 2:位置在走(音频时钟活着)但已渲染帧数 15s 不增长 = 视频管线死。
    // 仅原生引擎提供 renderedFrames;仅对有视频轨的流生效(纯音频/电台不误伤)。
    final frames =
        (_backend.diagnostics?.value['renderedFrames'] as num?)?.toInt();
    final frameStalled = (frames != null && frames >= 0 && v.size.width > 0)
        ? _frameStallDetector.sample(
            eligible: eligible,
            position: Duration(milliseconds: frames), // 帧计数当作推进量复用检测器
            now: now)
        : false;
    if (!posStalled && !frameStalled) {
      // 停滞已 ≥3s(未到重连阈值):亮出“缓冲中…”遮罩给用户反馈,不再静默冻屏。
      // 遮罩的撤除由 _listenToVideoController 的隐藏防抖负责(恢复进展后自动撤)。
      if (_posIsProgress &&
          eligible &&
          _stallDetector.stalledFor(now) >= const Duration(seconds: 3) &&
          _playState != PlayState.buffering) {
        setState(() => _playState = PlayState.buffering);
      }
      return;
    }
    final kind = posStalled ? '位置停滞' : '画面帧停滞';
    // 状态快照进日志中心:若仍有漏网形态,凭这条日志能直接定位卡死时的真实状态
    final snap = 'pos=${v.position.inSeconds}s frames=$frames '
        'playing=${v.isPlaying} buffering=${v.isBuffering} err=${v.hasError} '
        'state=$_playState pauseIntended=$_pauseIntended';
    if (_stallRetryTimes < 3) {
      _stallRetryTimes += 1;
      Logger.error('检测到播放卡死[$kind],重连($_stallRetryTimes/3): ${_channel.name}');
      LogStore.instance
          .w('player', '⚠ 卡死看门狗[$kind] $snap → 重连($_stallRetryTimes/3)');
      // A second stall on the same decoder should try another pipeline,
      // including FFmpeg software decoding on devices with broken hardware.
      if (_stallRetryTimes >= 2) _playbackPlan?.advance();
      _initializePlayer(fresh: false);
    } else if (_playbackPlan?.advance() ?? false) {
      _initializePlayer(fresh: false);
    } else {
      Logger.error('播放视频失败(卡死重连超限): ${_channel.name} | $_sourceLink');
      LogStore.instance.e('player', '✖ 卡死重连 3 次仍未恢复[$kind] $snap');
      setState(() {
        _playState = PlayState.failed;
      });
    }
  }

  /// 原生后端运行时诊断(真实音频解码器名/是否 FFmpeg 软解)→ 合并进 _streamInfo 供信息面板展示。
  void _onBackendDiag() {
    final diag = _backend.diagnostics;
    if (diag == null || !mounted) return;
    setState(() {
      _streamInfo = {..._streamInfo, ...diag.value};
    });
  }

  /// 播放中保持屏幕常亮:给 Activity 窗口挂 keep-screen-on,防 TV 屏保/息屏。
  /// 仅在状态变化时切换,避免每次 notify 都过平台通道。
  void _updateWakelock(bool on) {
    if (on == _wakelockOn) return;
    _wakelockOn = on;
    WakelockPlus.toggle(enable: on);
  }

  void _listenToVideoController() {
    if (!_hasBackend || !mounted) return;
    final value = _backend.notifier.value;
    _updateWakelock(value.isPlaying && !value.hasError);

    // Initialization owns startup recovery. Start the runtime buffering
    // watchdog after the engine is ready.
    if (_playState == PlayState.loading || _playState == PlayState.retrying)
      return;

    if (value.isBuffering) {
      // 缓冲期间取消“稳定播放”判定:抖动流会有一瞬 READY,不能借此重置重试计数
      _stableTimer?.cancel();
      _stableTimer = null;
      Logger.debug('视频正在缓冲...');
      if (!_isHandlingBuffering) {
        _isHandlingBuffering = true;
        _bufferingTimer?.cancel();
        _bufferingTimer = Timer(const Duration(seconds: 15), () {
          if (_backend.notifier.value.isBuffering) {
            if (_bufferingRetryTimes < 3) {
              _bufferingRetryTimes += 1;
              if (_bufferingRetryTimes >= 2) _playbackPlan?.advance();
              Logger.debug('长时间缓冲，从直播边缘重连...($_bufferingRetryTimes/3)');
              // 修复:原先 pause→seekTo(Duration.zero)→play 对直播是错的——seekTo(0) 会跳到
              // 可回看窗口最早端 / 未缓冲位置,反而触发新一轮缓冲并把播放点甩到直播边缘之后,
              // 导致「缓冲↔播放」无限震荡卡死。改为从直播边缘全量重连(与切台同款可靠恢复;
              // fresh:false 保留重试计数,超 3 次才停到失败页)。
              _initializePlayer(fresh: false);
            } else if (_playbackPlan?.advance() ?? false) {
              _initializePlayer(fresh: false);
            } else {
              // 长缓冲重试已达上限,不再无限重载,直接标记失败
              Logger.error('播放视频失败(长时间缓冲超限): ${_channel.name} | $_sourceLink');
              setState(() {
                _playState = PlayState.failed;
              });
            }
          }
          _isHandlingBuffering = false;
        });
      }
      // 缓冲遮罩「显示防抖」:缓冲持续 ≥1s 才显示遮罩,过滤边缘带宽下的高频微卡闪烁;
      // 初始加载阶段(未初始化)保持 loading 视图,不叠加遮罩。
      if (value.isInitialized) {
        _bufHideTimer?.cancel();
        _bufHideTimer = null;
        if (_playState != PlayState.buffering && _bufShowTimer == null) {
          _bufShowTimer = Timer(const Duration(milliseconds: 1000), () {
            _bufShowTimer = null;
            if (mounted && _backend.notifier.value.isBuffering) {
              setState(() => _playState = PlayState.buffering);
            }
          });
        }
      }
    } else {
      _bufferingTimer?.cancel();
      _isHandlingBuffering = false;
      if (value.isPlaying && !value.hasError) {
        _isHandlingError = false;
        // 关键:重试计数不在此处“见到播放就清零”——直播抖动会有一瞬 READY,若每次清零
        // 会击穿重试上限(_bufferingRetryTimes < 3 永远成立),恢复逻辑永不放弃 → 无限震荡。
        // 改为“连续稳定播放 12 秒”才重置计数;抖动流因此能累积到上限、正确退出到失败页。
        _stableTimer ??= Timer(const Duration(seconds: 12), () {
          _stableTimer = null;
          if (!mounted) return;
          final v = _backend.notifier.value;
          if (v.isPlaying && !v.isBuffering && !v.hasError) {
            _retryTimes = 0;
            _bufferingRetryTimes = 0;
            _stallRetryTimes = 0;
          }
        });
      }
      _bufShowTimer?.cancel();
      _bufShowTimer = null;
      // UI 状态被抖动打成 paused 后自动纠正:真实在播且用户没暂停,就该是 playing
      // (否则 _playState 永远卡在 paused —— 抖动期一瞬的 paused 无人扳回)。
      if (value.isPlaying && !_pauseIntended && _playState == PlayState.paused) {
        setState(() => _playState = PlayState.playing);
      }
      // 缓冲遮罩「隐藏防抖」:恢复后再等 ~0.8s 才撤遮罩,避免刚恢复又卡导致 show/hide 抖动。
      // 卡死停滞期间(位置 ≥3s 无进展)不撤 —— 那是卡死看门狗亮的反馈遮罩,恢复进展后才撤。
      if (_playState == PlayState.buffering && _bufHideTimer == null) {
        _bufHideTimer = Timer(const Duration(milliseconds: 800), () {
          _bufHideTimer = null;
          if (mounted &&
              !_backend.notifier.value.isBuffering &&
              // 位置不可信的后端上没有"卡死停滞"这回事,遮罩照常撤;
              // 否则 stalledFor 会因从不采样而永远停在初值,遮罩再也撤不掉。
              (!_posIsProgress ||
                  _stallDetector.stalledFor(DateTime.now()) <
                      const Duration(seconds: 3))) {
            setState(() => _playState = PlayState.playing);
          }
        });
      }
    }

    if (value.hasError) {
      Logger.warning('视频播放错误: ${value.errorDescription}');
      // 每次错误只处理一次,避免监听器重复触发导致计数瞬间打满/并发重载
      if (!_isHandlingError) {
        _isHandlingError = true;
        _handleLoadError(errorDescription: value.errorDescription);
      }
    } else if (!value.isPlaying &&
        !value.isBuffering &&
        _playState == PlayState.playing) {
      // 仅在「正在播放 → 暂停」这一真实转变时更新,不每帧重复 setState
      Logger.debug('视频暂停');
      setState(() {
        _playState = PlayState.paused;
      });
    }
    // 注意:此处不再每个监听回调都 setState(() {}) —— 视频每帧位置更新都会触发监听,
    // 整页无谓重建(每秒多次)。视图只依赖 _playState / 是否初始化,相关转变上面都已各自 setState。
  }

  void _toggleControlsVisibility() {
    if (_inPip) return; // PiP 小窗里不弹操作栏
    if (_controlsVisible) {
      cancelAutoCloseTimer();
      Navigator.of(context).pop();
    } else {
      _showBottomControls();
    }
  }

  void cancelAutoCloseTimer() {
    if (autoCloseTimer != null && autoCloseTimer!.isActive) {
      autoCloseTimer!.cancel();
      Logger.debug('取消定时器');
    }
  }

  /// (重新)开始 5 秒自动收起操作栏的倒计时;有交互时调用即可重置。
  /// 触发时直接 pop 掉操作栏那个 showGeneralDialog 顶层路由。
  void _startAutoCloseTimer() {
    cancelAutoCloseTimer();
    autoCloseTimer = Timer(const Duration(seconds: 5), () {
      if (mounted && _controlsVisible) {
        Navigator.of(context).pop();
      }
    });
  }

  void _showChannelSelectWidget(BuildContext context) {
    final mediaProvider = Provider.of<MediaProvider>(context, listen: false);
    final channels = mediaProvider.channels;
    final selectedChannel = _channel;

    if (_controlsVisible) {
      Navigator.of(context).pop();
    }

    PlayerDialogs.showChannelSelectWidget(
      context,
      channels,
      selectedChannel,
      (channel) {
        final index = mediaProvider.channels.indexOf(channel);
        _switchChannel(index - _currentIndex);
        Navigator.of(context).pop();
      },
    );
  }

  void _showSourceSwitcher(BuildContext context) {
    if (_controlsVisible) {
      Navigator.of(context).pop();
    }

    PlayerDialogs.showSourceSwitcher(context, _channel, _sourceLink,
        (link) async {
      setState(() {
        _sourceLink = link;
        _qualityOverrideUrl = null; // 换源 → 画质回到自动
        _hlsProbe = null; // 新源重新探测变体
        _hlsProbedLink = null;
      _audioTracks = [];
      });
      // 记住该频道的源选择,下次进入同一频道默认用它
      Provider.of<MediaProvider>(context, listen: false)
          .setPreferredSource(_channel.id, link);
      _initializePlayer();
      Navigator.of(context).pop();
    });
  }

  void _showBottomControls() {
    // 开始 5 秒自动收起倒计时(之前这里定时器体被注释掉了 → 操作栏永不自动关闭)
    _startAutoCloseTimer();

    Logger.debug('开启定时器');

    // 仅逻辑标记,build() 不读它 —— 不用 setState,避免控制条弹出时整页重建/视频闪一下
    _controlsVisible = true;

    // 操作栏开启期间监听焦点变化:切换按钮(遥控器移动焦点)即重置 5s 自动收起,
    // 避免正在浏览按钮时操作栏被收掉。
    FocusManager.instance.addListener(_resetAutoCloseOnFocus);

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Control Panel",
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (BuildContext buildContext, Animation<double> animation,
          Animation<double> secondaryAnimation) {
        final mediaProvider =
            Provider.of<MediaProvider>(context, listen: false);

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 1), end: const Offset(0, 0))
                .animate(CurvedAnimation(
                    parent: animation, curve: Curves.easeOutCubic)),
            child: PlayerActionsWidget(
              onFavorite: () async {
                if (await mediaProvider.isFavorite(_channel)) {
                  await mediaProvider.removeFavorite(_channel);
                  showToast(AppLocalizations.of(context)!.removedFromFavorites);
                } else {
                  await mediaProvider.addFavorite(_channel);
                  showToast(AppLocalizations.of(context)!.addedToFavorites);
                }
              },
              onFocusChange: () {
                // 有交互(如遥控器移动焦点)就重置倒计时,停手 5 秒后再自动收起
                _startAutoCloseTimer();
              },
              onPlayPause: (wasPlaying) {
                // 回调参数是按键前的状态:按下时在播 → 本次动作是“暂停”
                _pauseIntended = wasPlaying;
                setState(() {
                  _playState =
                      wasPlaying ? PlayState.paused : PlayState.playing;
                });
              },
              backend: _backend,
              favoriteChannels: widget.favoriteChannels,
              channel: _channel,
              sourceLink: _sourceLink,
              onRetryInit: () {
                _initializePlayer();
              },
              showChannelSelect: () {
                _showChannelSelectWidget(context);
              },
              showSourceSwitch: () {
                _showSourceSwitcher(context);
              },
              hasQualityOptions: _hasQualityOptions,
              showQualitySelect: () {
                _showQualitySwitcher(context);
              },
              showSleepTimer: () {
                _showSleepTimer(context);
              },
              hasAudioTracks: _audioTracks.length > 1,
              showAudioTrackSelect: () {
                _showAudioTrackSwitcher(context);
              },
              onToggleDiag: () {
                cancelAutoCloseTimer();
                Navigator.of(context).pop(); // 关闭操作栏
                _showStreamInfoSheet(context);
              },
              // 投屏(DLNA):仅非 TV 显示(TV 自己就是大屏)
              onCast: _isTv ? null : () => _showCastSheet(context),
            ),
          ),
        );
      },
    ).then((value) {
      cancelAutoCloseTimer();
      FocusManager.instance.removeListener(_resetAutoCloseOnFocus);
      // 同上:不 setState,关闭控制条时不触发整页重建
      _controlsVisible = false;
    });
  }

  /// 操作栏开启期间,焦点变化(切换按钮)即重置自动收起倒计时。
  void _resetAutoCloseOnFocus() {
    if (_controlsVisible) _startAutoCloseTimer();
  }

  /// 解析某频道应播放的源:优先用户记住的源(仍在列表中时),否则第一个。
  String _resolveSourceLink(Channel channel) {
    final media = Provider.of<MediaProvider>(context, listen: false);
    final preferred = media.preferredSourceLink(channel.id);
    if (preferred != null && channel.source.any((s) => s.link == preferred)) {
      return preferred;
    }
    return channel.source.first.link;
  }

  void _switchChannel(int delta) async {
    if (_channels.isEmpty) return;

    int newIndex = (_currentIndex + delta) % _channels.length;
    if (newIndex < 0) newIndex += _channels.length;

    Logger.debug('current:$_currentIndex,new:$newIndex');

    Channel newChannel = _channels[newIndex];

    setState(() {
      _channel = newChannel;
      _sourceLink = _resolveSourceLink(newChannel);
      _currentIndex = newIndex;
      _qualityOverrideUrl = null; // 切台 → 画质回到自动
      _hlsProbe = null; // 新频道重新探测变体
      _hlsProbedLink = null;
      _audioTracks = [];
    });

    _flashZapOsd(); // 切台信息浮层
    _initializePlayer();
  }

  /// 切台信息浮层(OSD):台标 + 频道名 + 当前/下一节目,显示 ~2.5s。
  void _flashZapOsd() {
    if (!mounted) return;
    setState(() => _zapOsdVisible = true);
    _zapOsdTimer?.cancel();
    _zapOsdTimer = Timer(const Duration(milliseconds: 2500), () {
      if (mounted) setState(() => _zapOsdVisible = false);
    });
  }

  /// 数字键输入(选台):累积数字,1.8s 后跳到对应频道号。
  void _onChannelDigit(int d) {
    _numberInput = '$_numberInput$d';
    if (_numberInput.length > 4) {
      _numberInput = _numberInput.substring(_numberInput.length - 4);
    }
    setState(() {});
    _numberTimer?.cancel();
    _numberTimer = Timer(const Duration(milliseconds: 1800), _commitChannelNumber);
  }

  void _commitChannelNumber() {
    final n = int.tryParse(_numberInput);
    _numberInput = '';
    if (mounted) setState(() {});
    if (n == null || _channels.isEmpty) return;
    final idx = (n - 1).clamp(0, _channels.length - 1); // 频道号 1-based
    if (idx != _currentIndex) _switchChannel(idx - _currentIndex);
  }

  void _handleKeyPress(RawKeyEvent event) {
    // 数字键选台:遥控器数字键累积输入频道号
    if (event is RawKeyDownEvent) {
      final lbl = event.logicalKey.keyLabel;
      if (lbl.length == 1) {
        final c = lbl.codeUnitAt(0);
        if (c >= 0x30 && c <= 0x39) {
          _onChannelDigit(c - 0x30);
          return;
        }
      }
    }
    if (event is RawKeyUpEvent &&
        (event.logicalKey == LogicalKeyboardKey.select ||
            event.logicalKey == LogicalKeyboardKey.contextMenu)) {
      _toggleControlsVisibility();
    } else if (event.logicalKey == LogicalKeyboardKey.arrowUp &&
        event is RawKeyUpEvent) {
      _switchChannel(-1);
    } else if (event.logicalKey == LogicalKeyboardKey.arrowDown &&
        event is RawKeyUpEvent) {
      _switchChannel(1);
    } else if ((event.logicalKey == LogicalKeyboardKey.arrowRight ||
            event.logicalKey == LogicalKeyboardKey.contextMenu) &&
        event is RawKeyUpEvent) {
      _showSourceSwitcher(context);
    } else if ((event.logicalKey == LogicalKeyboardKey.arrowLeft) &&
        event is RawKeyUpEvent) {
      _showChannelSelectWidget(context);
    }

    if (Platform.isMacOS || Platform.isWindows) {
      if (event.logicalKey == LogicalKeyboardKey.escape) {
        Navigator.of(context).pop();
      }

      if (event.logicalKey == LogicalKeyboardKey.enter ||
          event.logicalKey == LogicalKeyboardKey.numpadEnter ||
          event.logicalKey == LogicalKeyboardKey.space) {
        _toggleControlsVisibility();
      }
    }
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (details.primaryVelocity == null) return;

    if (details.primaryVelocity! < 0) {
      _switchChannel(-1);
    } else if (details.primaryVelocity! > 0) {
      _switchChannel(1);
    }
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    if (details.primaryVelocity == null) return;

    if (details.primaryVelocity! < 0) {
      _showChannelSelectWidget(context);
    } else if (details.primaryVelocity! > 0) {
      _showSourceSwitcher(context);
    }
  }

  /// 加载/重试中的展示:频道台标 + 名称 + 进度;重试时显示「第 N 次重新加载」。
  // 信息浮层:右侧滑出(和源选择一致),内容溢出内部滚动;含渲染面即时切换做 A/B。
  /// 按需探测 HLS 变体(同一地址只探一次;切源后重探)。
  /// 播放开始时调用以决定画质按钮可见性;信息面板打开时也会调用(带 setLocal 刷新浮层)。
  void _maybeProbeHls({void Function(void Function())? setLocal}) {
    if (_hlsProbing) return;
    if (_hlsProbedLink == _sourceLink && _hlsProbe != null) {
      if (setLocal != null) setLocal(() {});
      return;
    }
    _hlsProbing = true;
    final link = _sourceLink;
    probeHlsVariants(link, headers: _playSource.headers).then((r) {
      _hlsProbing = false;
      if (!mounted) return;
      if (link != _sourceLink) {
        _maybeProbeHls();
        return;
      }
      _hlsProbe = r;
      _hlsProbedLink = link;
      if (setLocal != null) setLocal(() {});
      setState(() {}); // 刷新动作栏画质按钮可见性
    }).catchError((_) {
      _hlsProbing = false;
    });
  }

  /// 画质(多码率)选择浮层
  void _showQualitySwitcher(BuildContext context) {
    if (_controlsVisible) {
      Navigator.of(context).pop();
    }
    final variants = _hlsProbe?.variants ?? const [];
    PlayerDialogs.showQualitySwitcher(
      context,
      variants,
      _qualityOverrideUrl,
      (variantUrl) async {
        setState(() {
          _qualityOverrideUrl = variantUrl;
        });
        _initializePlayer();
        if (mounted) Navigator.of(context).pop();
      },
    );
  }

  /// 投屏面板:把当前播放地址投到局域网 DLNA 设备;投出成功暂停本地播放。
  void _showCastSheet(BuildContext context) {
    if (_controlsVisible) Navigator.of(context).pop(); // 先关操作栏
    CastDeviceSheet.show(
      context,
      url: _playUrl,
      title: _channel.name,
      onCasted: () {
        _pauseIntended = true; // 投出后本地有意暂停
        _backend.pause();
      },
    );
  }

  void _showSleepTimer(BuildContext context) {
    if (_controlsVisible) Navigator.of(context).pop();
    PlayerDialogs.showSleepTimerSwitcher(context, (d) async {
      if (d == null) {
        sleepTimer.cancel();
      } else {
        sleepTimer.start(d, onFire: () {
          if (mounted) {
            _pauseIntended = true; // 睡眠定时到点,有意暂停
            _backend.pause();
            showToast(AppLocalizations.of(context)!.sleepStopped);
          }
        });
      }
      if (mounted) Navigator.of(context).pop();
    });
  }

  void _showAudioTrackSwitcher(BuildContext context) {
    if (_controlsVisible) Navigator.of(context).pop();
    PlayerDialogs.showAudioTrackSwitcher(context, _audioTracks, (id) async {
      await _backend.selectAudioTrack(id);
      final t = await _backend.getAudioTracks();
      if (mounted) {
        setState(() => _audioTracks = t);
        Navigator.of(context).pop();
      }
    });
  }

  /// 信息面板遥控器滚动:上下键按步长滚动(TV 无触屏,SingleChildScrollView 不响应方向键)。
  KeyEventResult _onInfoPanelKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (!_infoScroll.hasClients) return KeyEventResult.ignored;
    const step = 120.0;
    double? target;
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      target = _infoScroll.offset + step;
    } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      target = _infoScroll.offset - step;
    }
    if (target == null) return KeyEventResult.ignored;
    _infoScroll.animateTo(
      target.clamp(0.0, _infoScroll.position.maxScrollExtent),
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
    );
    return KeyEventResult.handled;
  }

  void _showStreamInfoSheet(BuildContext context) {
    final w = (MediaQuery.of(context).size.width * 0.34).clamp(300.0, 600.0);
    showGeneralDialog(
      context: context,
      barrierLabel: 'StreamInfo',
      barrierDismissible: true,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, __, ___) => Align(
        alignment: Alignment.centerRight,
        child: Focus(
          focusNode: _infoFocus,
          autofocus: true,
          onKeyEvent: _onInfoPanelKey,
          child: Container(
          width: w,
          height: MediaQuery.of(context).size.height,
          color: const Color.fromRGBO(0, 0, 0, 0.85),
          child: SafeArea(
            child: StatefulBuilder(
              builder: (ctx, setLocal) {
                _maybeProbeHls(setLocal: setLocal);
                // 面板是独立路由,播放页 setState 刷不到它;监听 diagnostics +
                // 后端状态,数据晚到时也能实时刷新(编码/码率/解码器等)。
                return ListenableBuilder(
                  listenable: Listenable.merge([
                    if (_backend.diagnostics != null) _backend.diagnostics!,
                    _backend.notifier,
                  ]),
                  builder: (_, __) => _buildStreamInfoContent(),
                );
              },
            ),
          ),
        ),
        ),
      ),
      transitionBuilder: (_, anim, __, child) => SlideTransition(
        position:
            Tween(begin: const Offset(1, 0), end: Offset.zero).animate(anim),
        child: child,
      ),
    );
  }

  /// 码流变体小节内容:列出 master 清单里的所有变体并标注最高档。
  List<Widget> _buildVariantRows(Widget Function(String, String) row) {
    final p = _hlsProbe;
    if (_hlsProbing && p == null) return [row('', '探测中…')];
    if (p == null) return [row('', '—')];
    if (p.notHls) return [row('', '非 HLS(直链)')];
    if (p.error != null) return [row('', '探测失败: ${p.error}')];
    if (!p.isMaster || p.variants.isEmpty) {
      // 单档清单:没有低清档可选 → ABR 不会是模糊主因
      return [row('', '单档清单(无多码率可选)')];
    }
    // master:列出每个变体,标注最高档
    final best = p.best;
    final rows = <Widget>[];
    for (final v in p.variants) {
      final isBest = v == best;
      final label = [
        v.resolution ?? '?',
        v.bitrateLabel,
        if (v.frameRate != null) '${v.frameRate}fps',
      ].join(' · ');
      rows.add(row(isBest ? '最高 ★' : '', label));
    }
    return rows;
  }

  Widget _buildStreamInfoContent() {
    final l = AppLocalizations.of(context)!;
    final size = _backend.notifier.value.isInitialized
        ? _backend.notifier.value.size
        : Size.zero;
    final res = size.width > 0
        ? '${size.width.toInt()}x${size.height.toInt()}'
        : '—';

    // 合并最新运行时诊断(原生引擎的编码/码率/帧率/解码器等),不依赖 setState 时序。
    final i = {..._streamInfo, ...?_backend.diagnostics?.value};
    String fmt(dynamic v) =>
        (v == null || v == -1 || v == '') ? '—' : v.toString();
    final theme = Theme.of(context).primaryColor;

    // 视频:分辨率(优先探流的宽高,否则用 controller.size)、编码、码率
    final vw = i['videoWidth'];
    final vRes = (vw is int && vw > 0) ? '${vw}x${i['videoHeight']}' : res;
    final vb = i['videoBitrate'];
    final vBitrate = (vb is int && vb > 0) ? '${vb ~/ 1000} kbps' : '—';
    // 音频:编码 + 采样率/声道
    String audioCodec() {
      final m = i['audioMime'];
      if (m == null) return '—';
      final sr = i['audioSampleRate'];
      final ch = i['audioChannels'];
      return [
        m,
        if (sr is int && sr > 0) '${sr}Hz',
        if (ch is int && ch > 0) '${ch}ch',
      ].join('  ');
    }

    Widget row(String k, String v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                  width: 92,
                  child: Text(k,
                      style: const TextStyle(
                          color: Colors.white60, fontSize: 12))),
              Expanded(
                  child: SelectableText(v,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 12))),
            ],
          ),
        );
    Widget header(String t) => Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 2),
          child: Text(t,
              style: TextStyle(
                  color: theme, fontSize: 13, fontWeight: FontWeight.bold)),
        );

    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: SingleChildScrollView(
          controller: _infoScroll,
          child: ValueListenableBuilder<bool>(
            valueListenable: useSurfaceView,
            builder: (_, surface, __) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(l.streamInfo,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold)),
                    const Spacer(),
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Icon(Icons.close,
                          color: Colors.white70, size: 20),
                    ),
                  ],
                ),
                const Divider(color: Colors.white24, height: 12),
                // 基本
                row(l.infoSource, _sourceLink),
                row(
                    l.infoRenderSurface,
                    _backend is NativePlayerBackend
                        ? 'SurfaceView (native)'
                        : _backend is MediaKitBackend
                      ? 'Texture (libmpv/FFmpeg)'
                      : (surface ? 'SurfaceView (HW VPP)' : 'Texture')),
                row(l.infoActiveDecoder, () {
                  final d = i['videoDecoder'];
                  if (d == null || d == '' || d == -1) return '—';
                  final hw = i['videoHardware'];
                  return hw == true
                      ? '$d (硬解)'
                      : (hw == false ? '$d (软解)' : '$d');
                }()),
                row(l.infoPlayState, _playState.name),
                // 视频
                header(l.secVideo),
                row(l.infoResolution, vRes),
                row(l.infoVideoCodec, fmt(i['videoMime'])),
                row(l.infoBitrate, vBitrate),
                row(l.infoTtff, _ttffMs != null ? '$_ttffMs ms' : '—'),
                // 音频
                header(l.secAudio),
                row(l.infoAudioCodec, audioCodec()),
                row(l.infoAudioDecoder, fmt(i['audioDecoder'])),
                row(
                    'FFmpeg',
                    _backend is MediaKitBackend
                        ? 'libmpv/FFmpeg'
                        : i['ffmpeg'] == true
                        ? '已启用(当前音轨软解)'
                        : (_backend is NativePlayerBackend ? '已启用' : '—')),
                // 缓冲/网络(原生引擎)
                header(l.secNetwork),
                row(
                    l.infoBuffered,
                    i['bufferedMs'] is num
                        ? '${(i['bufferedMs'] / 1000).toStringAsFixed(1)} s'
                        : '—'),
                row(
                    l.infoBandwidth,
                    i['bandwidthBps'] is num && i['bandwidthBps'] > 0
                        ? '${(i['bandwidthBps'] / 1000000).toStringAsFixed(1)} Mbps'
                        : '—'),
                row(l.infoDropped,
                    i['droppedFrames'] is num ? '${i['droppedFrames']}' : '—'),
                row(l.infoRebuffer,
                    i['rebufferCount'] is num ? '${i['rebufferCount']}' : '—'),
                row(
                    l.infoFrameRate,
                    i['frameRate'] is num && i['frameRate'] > 0
                        ? '${(i['frameRate'] as num).toStringAsFixed(0)} fps'
                        : '—'),
                row(
                    l.infoHdr,
                    i['isHdr'] == true
                        ? '是'
                        : (i['isHdr'] == false ? '否' : '—')),
                // 恢复/排障
                header(l.secRecovery),
                row(l.infoLastError,
                    _backend.notifier.value.errorDescription ?? '—'),
                row(l.infoRetries, '$_retryTimes'),
                // 码流变体(验证是否因 ABR 选了低清档)
                header(l.secVariants),
                ..._buildVariantRows(row),
                const SizedBox(height: 6),
                Text(l.infoTier2Hint,
                    style: const TextStyle(
                        color: Colors.white38, fontSize: 10)),
                const SizedBox(height: 8),
                // 渲染面切换仅对非 Android 的 video_player platformView 有意义;
                // Android 走原生引擎,这里不显示(避免无效操作)。
                if (!Platform.isAndroid && _backend is VideoPlayerBackend)
                  ElevatedButton.icon(
                    onPressed: () => setUseSurfaceView(!surface),
                    icon: const Icon(Icons.hd, size: 18),
                    label: Text(surface
                        ? '${l.infoSwitchRender} → Texture'
                        : '${l.infoSwitchRender} → SurfaceView'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingView() {
    final l = AppLocalizations.of(context)!;
    final retryAttempt = _retryTimes > 0 ? _retryTimes : _bufferingRetryTimes;
    final status =
        retryAttempt > 0 ? l.reloadingAttempt(retryAttempt) : l.loading;
    final logo = _channel.logo;
    final title = _channel.name.isNotEmpty ? _channel.name : _channel.id;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.10)),
            ),
            clipBehavior: Clip.antiAlias,
            alignment: Alignment.center,
            child: (logo != null && logo.isNotEmpty)
                ? Padding(
                    padding: const EdgeInsets.all(14),
                    child: CachedNetworkImage(
                      imageUrl: logo,
                      fit: BoxFit.contain,
                      errorWidget: (_, __, ___) => const Icon(Icons.live_tv,
                          color: Colors.white54, size: 40),
                    ),
                  )
                : const Icon(Icons.live_tv, color: Colors.white54, size: 40),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 22),
          const SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(strokeWidth: 2.4),
          ),
          const SizedBox(height: 14),
          Text(
            status,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  void _setSurfaceFullscreen() {
    if (!mounted) return;
    _backend.setSurfaceBounds(null, MediaQuery.of(context).devicePixelRatio);
  }

  /// 声明"当前可进系统画中画":仅 Android 且开关打开、且正在播放时为 true。
  /// 实际进入 PiP 由 MainActivity.onUserLeaveHint(回桌面)按此触发。
  void _setPipEligible(bool eligible) {
    if (!Platform.isAndroid || _isTv) return; // TV 不启用 PiP
    _pipChannel.invokeMethod('setEligible', eligible && pipOnLeave.value);
  }

  void _setSurfaceMini() {
    final media = MediaQuery.of(context);
    final rect = miniVideoRect(media.size, media.padding);
    _backend.setSurfaceBounds(rect, media.devicePixelRatio);
  }

  /// 返回:小窗开 && 在播 → 交接小窗续播(不销毁);否则正常关闭。
  void _handleBack() {
    if (!_hasBackend) {
      Provider.of<MiniPlayerController>(context, listen: false).clearReference();
      Navigator.of(context).pop();
      return;
    }
    final v = _backend.notifier.value;
    final mini = Provider.of<MiniPlayerController>(context, listen: false);
    bool canUseMini = true;
    try {
      canUseMini =
          Provider.of<ProMembership>(context, listen: false).canUseLanPro;
    } catch (_) {}
    if (canUseMini &&
        miniPlayerOnExit.value &&
        _hasBackend &&
        v.isPlaying &&
        !v.hasError) {
      _handedOff = true;
      _setSurfaceMini();
      mini.enterMini(_backend, _channel, widget.favoriteChannels);
    } else {
      mini.clearReference();
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        // 操作栏开着时,返回键应先关操作栏,而不是直接退到首页。
        // (操作栏是顶层对话框路由会自行关闭;但切台等场景会留下 _controlsVisible
        //  残留为 true,此时返回落到播放页 → 先吞掉并复位,不退出。)
        if (_controlsVisible) {
          cancelAutoCloseTimer();
          _controlsVisible = false;
          if (mounted) setState(() {});
          return;
        }
        _handleBack();
      },
      child: RawKeyboardListener(
      focusNode: _focusNode,
      onKey: _handleKeyPress,
      child: GestureDetector(
        onVerticalDragEnd: _onVerticalDragEnd,
        // iOS:横向滑动(左/右)直接返回首页(无硬件返回键);其它平台维持换台/换源
        onHorizontalDragEnd:
            Platform.isIOS ? (_) => _handleBack() : _onHorizontalDragEnd,
        onTap: () {
          _toggleControlsVisibility();
        },
        child: Scaffold(
          // 原生引擎:视频在 Flutter 之下的 SurfaceView 上,播放页必须透明才能露出来;
          // video_player:维持黑底。(其它页靠主题全局黑底防透黑)
          backgroundColor: (_hasBackend && _backend is NativePlayerBackend)
              ? Colors.transparent
              : Colors.black,
          body: Stack(
            fit: StackFit.expand,
            children: [
              // 加载/失败时铺首页同款模糊背景图(正在播放视频时仍黑底),加载页不再纯黑
              if (_playState == PlayState.failed ||
                  _playState == PlayState.loading ||
                  _playState == PlayState.retrying ||
                  !(_backend.notifier.value.isInitialized &&
                      _backend.notifier.value.aspectRatio > 0))
                Positioned.fill(
                  child: BgWrapper(child: const SizedBox.shrink()),
                ),
              Center(
                child: Stack(
                  fit: StackFit.loose,
                  children: [
                    if (_playState == PlayState.failed)
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.cloud_off,
                              color: Colors.white,
                              size: 80,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              AppLocalizations.of(context)!.loadingFailed,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 16),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                XTextButton(
                                  text: AppLocalizations.of(context)!.retry,
                                  type: XTextButtonType.primary,
                                  onPressed: () {
                                    _initializePlayer();
                                  },
                                ),
                                const SizedBox(width: 16),
                                XTextButton(
                                  text: AppLocalizations.of(context)!.back,
                                  onPressed: () => Navigator.of(context).pop(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    else if (_playState == PlayState.loading ||
                        _playState == PlayState.retrying)
                      _buildLoadingView()
                    else if (_backend.notifier.value.isInitialized &&
                        _backend.notifier.value.aspectRatio > 0)
                      _backend.buildView()
                    else
                      // 控制器尚未就绪时显示加载,避免渲染未初始化播放器导致黑屏空白
                      _buildLoadingView(),
                    if (_playState == PlayState.buffering)
                      Positioned.fill(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const CircularProgressIndicator(
                                color: Colors.white,
                              ),
                              Text(
                                AppLocalizations.of(context)!.buffering,
                                style: const TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // 切台信息浮层(OSD):台标 + 频道名 + 当前/下一节目
              if (_zapOsdVisible)
                Positioned(
                  left: 24,
                  top: 24,
                  child: IgnorePointer(child: _buildZapOsd()),
                ),
              // 数字键选台:输入中的频道号
              if (_numberInput.isNotEmpty)
                Positioned(
                  right: 24,
                  top: 24,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _numberInput,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.none),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
    );
  }

  /// 切台信息浮层内容:台标 + 序号·频道名 + 当前/下一节目。
  Widget _buildZapOsd() {
    final info = programmeInfo;
    final cur = info.$2;
    final next = info.$3;
    return Material(
      color: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 440),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.72),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_channel.logo != null && _channel.logo!.isNotEmpty) ...[
              CachedNetworkImage(
                imageUrl: _channel.logo!,
                height: 44,
                fit: BoxFit.contain,
                errorWidget: (_, __, ___) => const SizedBox(width: 0),
              ),
              const SizedBox(width: 12),
            ],
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_currentIndex + 1}. ${_channel.name.isNotEmpty ? _channel.name : _channel.id}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.none),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (cur != null)
                    Text(
                      cur.title,
                      style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          decoration: TextDecoration.none),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  if (next != null)
                    Text(
                      '${AppLocalizations.of(context)!.epgNext} ${next.title}',
                      style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 12,
                          decoration: TextDecoration.none),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
