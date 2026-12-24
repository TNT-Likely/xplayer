// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'xplayer';

  @override
  String get appDescription => '一个免费、开源的IPTV/M3U播放器';

  @override
  String get settings => '设置';

  @override
  String get switchLanguage => '切换语言';

  @override
  String get currentVersion => '当前版本';

  @override
  String get favorites => '收藏';

  @override
  String get refreshChannels => '刷新频道';

  @override
  String get refreshProgrammes => '刷新节目单';

  @override
  String get playlist => '播放列表';

  @override
  String get epg => '节目单';

  @override
  String get epgEmptyTitle => '当前播放列表暂无节目单';

  @override
  String get epgEmptyHint => '在「播放列表」里添加带 EPG(x-tvg-url)的源后,这里就能看到节目时间表。';

  @override
  String get selectLanguage => '选择语言';

  @override
  String get cancel => '取消';

  @override
  String get updatingChannels => '更新频道中...';

  @override
  String get channelsUpdatedSuccessfully => '频道更新成功';

  @override
  String channelsUpdateFailed(Object error) {
    return '频道更新失败：$error';
  }

  @override
  String get programmesUpdatedSuccessfully => '节目单更新成功';

  @override
  String programmesUpdateFailed(Object error) {
    return '节目单更新失败：$error';
  }

  @override
  String get addPlaylist => '添加播放列表';

  @override
  String get noChannelsFound => '找不到频道～';

  @override
  String get selectPlaylist => '选择播放列表';

  @override
  String get back => '返回';

  @override
  String get addPlaylistTooltip => '添加播放单';

  @override
  String get deleteSuccess => '删除成功';

  @override
  String get updateSuccess => '更新成功';

  @override
  String get refreshSuccess => '成功刷新';

  @override
  String refreshFailed(Object error) {
    return '刷新失败：$error';
  }

  @override
  String get favorited => '已收藏';

  @override
  String get favorite => '收藏';

  @override
  String get removedFromFavorites => '已取消收藏';

  @override
  String get addedToFavorites => '已添加到收藏';

  @override
  String operationFailed(Object error) {
    return '操作失败：$error';
  }

  @override
  String get noInternet => '无网络';

  @override
  String get channelSource => '频道源';

  @override
  String get play => '播放';

  @override
  String get channelList => '频道列表';

  @override
  String get source => '源';

  @override
  String get refresh => '刷新';

  @override
  String get pause => '暂停';

  @override
  String get channelSelect => '频道选择';

  @override
  String get sourceSwitch => '源切换';

  @override
  String get programme => '节目';

  @override
  String get unfavorite => '取消收藏';

  @override
  String get timeFormat => 'HH:mm';

  @override
  String get editPlaylist => '编辑播放单';

  @override
  String get add => '新增';

  @override
  String get save => '保存';

  @override
  String get name => '名称';

  @override
  String get url => 'URL';

  @override
  String get nameAndUrlRequired => '名称和 URL 不能为空';

  @override
  String get edit => '编辑';

  @override
  String get delete => '删除';

  @override
  String get confirmDelete => '确认删除';

  @override
  String get areYouSureToDelete => '你确定要删除这个项目吗？';

  @override
  String get confirm => '确定';

  @override
  String get pleaseSelect => '请选择';

  @override
  String get unknownOption => '未知选项';

  @override
  String get loadingFailed => '加载失败';

  @override
  String get retrying => '尝试重新';

  @override
  String get loading => '加载中';

  @override
  String get buffering => '缓冲中...';

  @override
  String get remoteInput => '远程输入';

  @override
  String get selectTv => '选择 TV 设备';

  @override
  String get send => '发送';

  @override
  String connectedTo(Object host, Object name) {
    return '已连接: $name@$host';
  }

  @override
  String get remoteKeys => '遥控按键';

  @override
  String get up => '上';

  @override
  String get down => '下';

  @override
  String get left => '左';

  @override
  String get right => '右';

  @override
  String get ok => '确定';

  @override
  String get deleteKey => '删除';

  @override
  String get inputPlaceholder => '输入文本发送到 TV';

  @override
  String get pickLocalM3u => '选择本地 M3U';

  @override
  String get nameAndUrlOrFileRequired => '名称和 URL 或本地文件必须填写其一';

  @override
  String get testChannels => '测试频道';

  @override
  String get testing => '测试中';

  @override
  String get testingChannels => '正在测试频道...';

  @override
  String get testCompleted => '测试完成';

  @override
  String testFailed(Object error) {
    return '测试失败：$error';
  }

  @override
  String get testCancelled => '已取消测试';

  @override
  String get checkUpdate => '检查更新';

  @override
  String get checkingUpdate => '正在检查更新...';

  @override
  String checkUpdateFailed(Object error) {
    return '检查更新失败：$error';
  }

  @override
  String get alreadyLatestVersion => '当前已是最新版本';

  @override
  String get permissionDenied => '权限被拒绝';

  @override
  String get permissionDeniedMessage => '应用需要安装权限才能完成更新。\n是否前往设置页面授予权限？';

  @override
  String get goToSettings => '前往设置';

  @override
  String get cachedVersionFound => '发现缓存版本';

  @override
  String get cachedVersionMessage => '检测到已下载的安装包：';

  @override
  String get version => '版本';

  @override
  String get size => '大小';

  @override
  String get downloadTime => '下载时间';

  @override
  String get useCachedVersion => '是否使用缓存的安装包？';

  @override
  String get useCache => '使用缓存';

  @override
  String get redownload => '重新下载';

  @override
  String newVersionFound(Object version) {
    return '发现新版本 $version';
  }

  @override
  String get updateContent => '更新内容：';

  @override
  String get noReleaseNotes => '暂无更新说明';

  @override
  String get later => '稍后';

  @override
  String get updateNow => '立即更新';

  @override
  String get installUpdate => '安装更新';

  @override
  String get downloadComplete => '下载完成，是否立即安装？';

  @override
  String get installNow => '立即安装';

  @override
  String get downloadingUpdate => '下载更新';

  @override
  String downloading(Object progress) {
    return '正在下载... $progress%';
  }

  @override
  String get downloadInBackground => '后台下载';

  @override
  String get recommendedSources => '推荐源';

  @override
  String get recommendedSourcesDesc => '一键添加 iptv-org 公开直播源';

  @override
  String get presetChina => '中国';

  @override
  String get presetSports => '体育';

  @override
  String get presetNews => '新闻';

  @override
  String get presetAll => '全部频道';

  @override
  String get presetDisclaimer => '直播源来自公开的开源直播源项目，仅做聚合，可随时删除。';

  @override
  String get search => '搜索';

  @override
  String get searchChannelsHint => '搜索频道名称';

  @override
  String get allGroups => '全部';

  @override
  String get groups => '分组';

  @override
  String get updateProxy => '网络代理';

  @override
  String get updateProxyHint =>
      'HTTP 代理（host:port），在受限网络下加速下载;留空直连。注意:直播流本身无法走 HTTP 代理(播放器限制)。';

  @override
  String get proxyForUpdate => '用于应用更新下载';

  @override
  String get proxyForSource => '用于拉取直播源 / EPG';

  @override
  String reloadingAttempt(Object count) {
    return '第$count次重新加载…';
  }

  @override
  String get filterTitle => '搜索与筛选';

  @override
  String get itemSize => '显示大小';

  @override
  String get themeColor => '主题色';

  @override
  String get noProgramme => '该频道暂无节目单';

  @override
  String get exitAppTitle => '退出应用';

  @override
  String get exitAppMessage => '确定要退出应用吗？';

  @override
  String get exit => '退出';

  @override
  String get retry => '重试';

  @override
  String get operationHints => '操作说明';

  @override
  String get hintSwitchChannel => '切换频道：↑↓ 键 或 上下滑动';

  @override
  String get hintChannelList => '频道列表：← 键 或 左滑';

  @override
  String get hintSwitchSource => '切换源：→ 键 或 右滑';

  @override
  String get hintMenu => '呼出菜单：OK 键 或 单击屏幕';

  @override
  String get hintGotIt => '知道了';

  @override
  String get hideUnplayable => '隐藏无法播放';

  @override
  String get autoRefreshOnLaunch => '启动时自动更新';

  @override
  String nowPlaying(Object title) {
    return '正在:$title';
  }

  @override
  String get diagLog => '日志中心';

  @override
  String get openSourceLicenses => '开源许可';

  @override
  String get githubTvHint => '请在手机或电脑浏览器中访问该地址:';

  @override
  String get recentlyPlayed => '最近播放';

  @override
  String get showRecentOnHome => '首页最近播放';

  @override
  String get showFavoritesOnHome => '首页收藏';

  @override
  String get playlistNameExists => '已存在同名播放列表';

  @override
  String get epgNext => '下一个';

  @override
  String epgRemaining(Object min) {
    return '剩 $min 分钟';
  }

  @override
  String get castToTv => '投屏到电视';

  @override
  String castingTo(Object name) {
    return '正在投到:$name';
  }

  @override
  String get stopCast => '停止投屏';

  @override
  String get castSearching => '正在搜索设备…';

  @override
  String get castNoDevice => '未发现可投设备';

  @override
  String get castNoDeviceHint => '请确认电视与手机在同一 Wi-Fi,且电视已开启投屏/DLNA';

  @override
  String castStarted(Object name) {
    return '已投到 $name';
  }

  @override
  String get castFailed => '投屏失败,该设备可能不支持此源';

  @override
  String get tvResumeHint => '按 菜单键 继续观看';

  @override
  String get miniPlayerOnExit => '返回小窗续播';

  @override
  String get miniPlayerOnExitHint => '从播放页返回首页时,在右下角小窗继续播放';

  @override
  String get pipOnLeave => '回桌面画中画';

  @override
  String get pipOnLeaveHint => '离开应用回到系统桌面时,用系统画中画继续播放';

  @override
  String get lanSync => '局域网同步';

  @override
  String get lanSyncOpen => '开放同步';

  @override
  String get lanSyncOpenHint => '开启期间,局域网内其它设备可拉取本机配置。';

  @override
  String get lanSyncStop => '关闭';

  @override
  String get lanSyncSearching => '正在搜索设备…';

  @override
  String lanSyncRemaining(int s) {
    return '$s 秒后自动关闭';
  }

  @override
  String get syncApply => '应用';

  @override
  String get syncPreviewTitle => '预览同步';

  @override
  String get syncSecPlaylists => '播放列表';

  @override
  String get syncSecSettings => '应用设置';

  @override
  String get syncFailed => '拉取配置失败';

  @override
  String syncResult(int pl, int fav, int st) {
    return '已应用:播放列表 $pl、收藏 $fav、设置 $st';
  }

  @override
  String get allChannels => '全部频道';

  @override
  String get clearAll => '清除';

  @override
  String get sleepTimer => '睡眠定时';

  @override
  String get sleepOff => '关闭';

  @override
  String sleepMinutes(int n) {
    return '$n 分钟';
  }

  @override
  String get sleepStopped => '睡眠定时已停止播放';

  @override
  String get audioTrack => '音轨';

  @override
  String get secNetwork => '缓冲/网络';

  @override
  String get secRecovery => '恢复';

  @override
  String get infoBuffered => '缓冲';

  @override
  String get infoBandwidth => '网速估算';

  @override
  String get infoDropped => '丢帧';

  @override
  String get infoRebuffer => '重缓冲次数';

  @override
  String get infoFrameRate => '帧率';

  @override
  String get infoHdr => 'HDR';

  @override
  String get infoLastError => '最近错误';

  @override
  String get infoRetries => '重试次数';

  @override
  String get logLevelDebug => '调试';

  @override
  String get logLevelInfo => '信息';

  @override
  String get logLevelWarning => '警告';

  @override
  String get logLevelError => '错误';

  @override
  String get renderMode => '渲染模式';

  @override
  String get renderModeHint => '开 = SurfaceView(电视更清晰);关 = 纹理(更兼容)';

  @override
  String get playerEngine => '播放引擎';

  @override
  String get playerEngineNative => '原生 (SurfaceView)';

  @override
  String get playerEngineVideoPlayer => 'video_player';

  @override
  String get streamInfo => '信息';

  @override
  String get infoChannel => '频道';

  @override
  String get infoSource => '来源';

  @override
  String get infoRenderSurface => '渲染面';

  @override
  String get infoPlayState => '播放状态';

  @override
  String get infoResolution => '分辨率';

  @override
  String get infoCodecs => '轨道编码';

  @override
  String get infoTtff => '首帧耗时';

  @override
  String get infoSwitchRender => '切换渲染面';

  @override
  String get secVideo => '视频';

  @override
  String get secAudio => '音频';

  @override
  String get secVariants => '码流变体';

  @override
  String get quality => '画质';

  @override
  String get actionCast => '投屏';

  @override
  String get actionSleep => '睡眠';

  @override
  String get actionRotate => '旋转';

  @override
  String get actionDiag => '诊断';

  @override
  String get qualityAuto => '自动';

  @override
  String get infoActiveDecoder => '活动解码器';

  @override
  String get infoVideoCodec => '视频编码';

  @override
  String get infoBitrate => '码率';

  @override
  String get infoAudioCodec => '音频编码';

  @override
  String get infoAudioDecoder => '音频解码器';

  @override
  String get infoTier2Hint => '丢帧/卡顿/Audio Path/AV 同步等指标需后续(挂 ExoPlayer 分析器)';

  @override
  String get proStudio => '节目工作台';

  @override
  String get proStudioLead => '找频道，追喜欢的节目';

  @override
  String get proStudioDescription => '一次搜索所有播放列表。节目单更新时，自动找出你关注的节目。';

  @override
  String get proChannelFinder => '跨列表找频道';

  @override
  String get proChannelDetail => '按名称在已导入的列表中查找频道，点一下即可播放。';

  @override
  String get proProgrammeFinder => '搜索正在播和即将播出的节目';

  @override
  String get proProgrammeDetail => '输入节目名称，查看播出频道和时间。';

  @override
  String get proTracker => '关键词追踪节目';

  @override
  String get proTrackerDetail => '保存节目关键词，每次刷新节目单都能看到接下来有哪些场次。';

  @override
  String get proLifetime => '永久会员';

  @override
  String get proYearly => '年度会员';

  @override
  String get proMonthly => '月度会员';

  @override
  String get proOneTime => '一次买断';

  @override
  String get proAnnualRenew => '每年自动续费';

  @override
  String get proMonthlyRenew => '每月自动续费';

  @override
  String get proActive => '已开通';

  @override
  String get proMember => '我的会员';

  @override
  String get proPlans => '选择会员方案';

  @override
  String get proLifetimeBuy => '购买永久会员';

  @override
  String get proSubscribe => '订阅';

  @override
  String get proRestore => '恢复购买';

  @override
  String get proManage => '管理订阅';

  @override
  String get proTerms => '使用条款';

  @override
  String get proPrivacy => '隐私政策';

  @override
  String get proUnavailable => '暂时无法从 App Store 获取价格。';

  @override
  String get proStateError => '未能核对购买记录，请重试。';

  @override
  String get proRetry => '重试';

  @override
  String get proUnsupported => '会员功能需要 iOS 15、iPadOS 15、macOS 12 或更高版本。';

  @override
  String get proRestoreNone => '此 Apple 账户没有可恢复的有效会员。';

  @override
  String get proRestored => '已恢复会员权益。';

  @override
  String get proPending => '购买请求正在等待批准。';

  @override
  String get proPurchased => 'Pro 会员已开通。';

  @override
  String get proStoreError => 'App Store 暂时无法完成此操作，请重试。';

  @override
  String get proCancelNotice => '买断后，苹果仍会续订你现有的订阅。请在 Apple 账户中取消续订，避免再次扣费。';

  @override
  String get proContinue => '继续';

  @override
  String get proBack => '返回';

  @override
  String get proSubscriptionNote =>
      '确认购买后由 Apple 账户扣款。月度和年度会员会自动续费，可在 Apple 账户中取消。永久会员仅扣款一次。三种方案权益相同。';

  @override
  String get proOpenStudio => '打开节目工作台';

  @override
  String get proChannelsTab => '频道';

  @override
  String get proShowsTab => '节目';

  @override
  String get proFollowingTab => '追踪';

  @override
  String get proChannelQuery => '搜索频道名称';

  @override
  String get proShowQuery => '搜索节目名称';

  @override
  String get proFollow => '追踪此关键词';

  @override
  String get proUnfollow => '移除关键词';

  @override
  String get proEmptyLibrary => '先导入一个含频道的播放列表，即可使用节目工作台。';

  @override
  String get proNoGuide => '还没有后续节目。可刷新节目单，或添加带有 XMLTV 节目单的播放列表。';

  @override
  String get proNoMatches => '没有匹配结果，试试其他关键词。';

  @override
  String get proNoFollowing => '在「节目」中搜索名称并追踪关键词，这里会显示匹配的播出场次。';

  @override
  String get proFollowEmpty => '最新节目单中暂时没有匹配这些关键词的场次。';

  @override
  String get proPartial => '部分播放列表未能载入，可刷新重试。';

  @override
  String get proRefresh => '刷新节目单和频道列表';

  @override
  String get proNow => '正在直播';

  @override
  String get proBrowsePlans => '查看会员方案';

  @override
  String get proWatchTitle => '追踪的关键词';

  @override
  String get proOpenChannel => '播放频道';

  @override
  String get proLocalError => '未能在本机保存更改。';

  @override
  String get proLead => '跨端同步、大屏投屏与节目追踪';

  @override
  String get proDescription =>
      '基础播放、节目单、小窗续播与启动自动更新全部免费。Pro 解锁多设备协同工作流：跨设备配置快照与勾选恢复、局域网同步电视/电脑、手机推链、DLNA 投屏与节目关键词追踪。';

  @override
  String get proBenefitSnapshotTitle => '跨设备配置快照与选择性恢复';

  @override
  String get proBenefitSnapshotDetail =>
      '将在线列表、收藏、设置与追踪词打包为配置快照，在 iPhone、iPad、Mac 间自动合并，并支持逐项预览与勾选恢复。';

  @override
  String get proBenefitLanTitle => '局域网跨端同步（Android 电视 / 电脑）';

  @override
  String get proBenefitLanDetail =>
      '同一 Wi-Fi 下与 Android 电视、Windows/Mac 等设备预览并同步播放列表、收藏与代理配置，免去重复配置。';

  @override
  String get proBenefitRemoteTitle => '手机传送长链接到电视';

  @override
  String get proBenefitRemoteDetail =>
      '在手机粘贴长串 M3U 或节目单地址直接发送到电视端 XPlayer，告别遥控器逐字输入。';

  @override
  String get proBenefitCastTitle => 'DLNA 一键投屏电视';

  @override
  String get proBenefitCastDetail => '发现局域网内兼容的电视与机顶盒，一键将直播频道投到大屏观看。';

  @override
  String get proBenefitTrackerTitle => '节目关键词追踪';

  @override
  String get proBenefitTrackerDetail => '在节目工作台保存节目关键词，每次刷新节目单自动汇总全列表的后续播出场次。';

  @override
  String get proLegacyNotice =>
      '感谢早期支持：你已保留局域网配置同步、手机传送长链接与 DLNA 投屏权益；升级 Pro 可解锁跨设备配置快照勾选恢复与节目关键词追踪。';

  @override
  String get proUnlockAction => '解锁 Pro';

  @override
  String get drawerSecSync => '跨端与同步';

  @override
  String get icloudSync => '云端配置快照';

  @override
  String get icloudSyncSubtitle =>
      '将在线播放列表、收藏频道、应用设置与节目追踪词打包为 XPlayer 配置快照，支持在你的 Apple 设备间自动合并与逐项勾选恢复（数据私密保存在你本人的 Apple 账户 iCloud 空间中）。';

  @override
  String get icloudCloudCardTitle => '最新云端快照';

  @override
  String get icloudNoSnapshot => '云端暂无配置快照';

  @override
  String get icloudNoAccount =>
      '未检测到可用的 iCloud 账户。请先在系统「设置」中登录 Apple 账户并开启 iCloud，然后刷新。';

  @override
  String get icloudSimulatorBadge => '本地模拟器测试环境';

  @override
  String icloudSnapshotFrom(String device, String time) {
    return '来自 $device · $time';
  }

  @override
  String icloudSnapshotCounts(int playlists, int favorites, int followed) {
    return '$playlists 个列表 · $favorites 个收藏 · $followed 个追踪词';
  }

  @override
  String get icloudAutoSync => '自动快照与多端合并';

  @override
  String get icloudAutoSyncHint => '列表、收藏或追踪词变更后自动更新快照，并在其他 Apple 设备打开时自动合并';

  @override
  String get icloudLocalSection => '本机待打包配置';

  @override
  String icloudLocalFileSkipped(int count) {
    return '已跳过 $count 个本机文件列表（file://），换机后需单独导入原文件。';
  }

  @override
  String get icloudUploadNow => '立即保存配置快照';

  @override
  String get icloudRestoreAll => '一键合并恢复到此设备';

  @override
  String get icloudRestoreSelective => '预览并勾选恢复内容…';

  @override
  String get icloudClearBackup => '清除云端快照';

  @override
  String get icloudClearConfirm => '确定要清除云端保存的配置快照吗？本机已有列表和收藏不会受影响。';

  @override
  String get icloudUploadSuccess => '配置快照已保存。';

  @override
  String get icloudClearedSuccess => '已清除云端配置快照。';

  @override
  String get icloudPayloadTooLarge => '配置快照体积超出同步上限，请精简列表后重试。';

  @override
  String get icloudSyncError => '配置快照同步暂时不可用，请稍后重试。';

  @override
  String get syncSecFollowed => '节目追踪关键词';

  @override
  String get proTrackerGateHint =>
      '跨列表搜索频道和节目免费使用；开通 XPlayer Pro 可保存关键词，每次刷新节目单时自动汇总后续播出场次。';

  @override
  String get emptyStateTitle => '导入 M3U 播放列表即可开始';

  @override
  String get emptyStateGuidance =>
      'XPlayer 是一款纯净的 M3U 播放器，不内置电视直播频道。导入你自己的 M3U/M3U8 列表即可观看，并可轻松同步到 Android TV、Windows 与 Mac。';

  @override
  String get pasteM3uUrl => '粘贴 M3U 链接导入';

  @override
  String get pasteM3uClipboardEmpty =>
      '剪贴板中未找到有效链接，请先复制 http/https 开头的 M3U/M3U8 链接';

  @override
  String get loadSamplePlaylist => '加载示例测试源';

  @override
  String get loadSamplePlaylistHint => '一键导入 2 个公开演示流与滚动节目单（EPG），快速体验播放与节目单。';

  @override
  String get emptySamplePlaylistName => 'XPlayer 示例';
}
