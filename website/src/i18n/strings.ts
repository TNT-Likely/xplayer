// 站点文案(中英)。页面只取字符串渲染,改文案改这里即可。
export type Locale = 'en' | 'zh';

const REPO = 'https://github.com/TNT-Likely/xplayer';
const RELEASES = `${REPO}/releases/latest`;
const APPSTORE = 'https://apps.apple.com/app/id6783271337';
const LAST_UPDATED = '2026-07-14';

const en = {
  site: {
    brand: 'XPlayer',
    tagline: 'A free, open-source IPTV / M3U player for all your screens.',
    repo: REPO,
    releases: RELEASES,
    appStore: APPSTORE,
    langSwitchHref: '/zh/',
    langSwitchLabel: '中文',
  },
  nav: { home: 'Home', privacy: 'Privacy', terms: 'Terms', support: 'Support' },
  index: {
    heroTitle: 'Watch IPTV anywhere, on any screen.',
    heroSubtitle:
      'XPlayer is a free, open-source IPTV / M3U player. Import your own M3U / M3U8 playlists and XMLTV guides — with channel grouping, search, favorites, cross-platform LAN sync, and phone-to-TV remote URL input across iPhone / Mac and Android TV / Windows / Linux.',
    ctaAppStore: 'Download on the App Store',
    ctaDownload: 'Other platforms',
    ctaGithub: 'GitHub',
    platforms: 'Android (phone / tablet / TV) · iOS / iPad · macOS · Windows · Linux',
    appStoreNote:
      'App Store (iPhone, iPad, Mac): available globally including mainland China — pure player requiring your own M3U / M3U8 playlists (no built-in TV channels).',
    availabilityNote:
      'Android, Android TV, Windows & Linux builds are available on GitHub Releases with optional public lists.',
    featuresTitle: 'Features',
    features: [
      {
        h: '📺 Bring your own M3U / M3U8',
        p: 'Import any M3U / M3U8 URL or local file. The App Store version is a pure player with no built-in channels; GitHub Releases builds also include optional public lists.',
      },
      {
        h: '🔁 Cross-platform LAN sync',
        p: 'Manage playlists on iPhone or Mac and sync playlists, favorites, proxy and settings over LAN to Android TV, Windows or Linux with item-by-item preview.',
      },
      {
        h: '📱 Phone-to-TV URL input',
        p: 'Paste long M3U or XMLTV URLs on your phone and push them straight to XPlayer on Android TV over the same Wi-Fi in real time.',
      },
      {
        h: '🔎 Grouping, search & favorites',
        p: 'Filter by group, search by name across thousands of channels, and star favorites for instant access.',
      },
      {
        h: '🗓️ XMLTV EPG & Apple Pro',
        p: 'XMLTV programme guide support, plus optional XPlayer Pro on App Store (iCloud multi-snapshot backup & selective restore, DLNA cast, programme keyword tracking).',
      },
      {
        h: '🖥️ Every platform',
        p: 'One codebase for iPhone / iPad, macOS, Android (phone / tablet / TV), Windows and Linux.',
      },
    ],
    shotsTitle: 'Screenshots',
    shots: [
      { src: '/screenshots/home.png', alt: 'XPlayer channel grid', caption: 'Browse, group & search channels' },
      { src: '/screenshots/player.png', alt: 'XPlayer playing a live channel', caption: 'Live playback, simple controls' },
      { src: '/screenshots/search-en.png', alt: 'XPlayer channel search', caption: 'Instant search by name' },
      { src: '/screenshots/groups-en.png', alt: 'XPlayer channel groups', caption: 'Jump to any group' },
      { src: '/screenshots/remote-en.png', alt: 'XPlayer phone-to-TV remote', caption: 'Type on your phone, send to TV' },
    ],
    shotsMoreTitle: 'iPad & macOS screenshots',
    shotsMore: [
      { src: '/screenshots/ipad-home.png', alt: 'XPlayer on iPad — channel grid' },
      { src: '/screenshots/ipad-player.png', alt: 'XPlayer on iPad — live playback' },
      { src: '/screenshots/ipad-groups-en.png', alt: 'XPlayer on iPad — channel groups' },
      { src: '/screenshots/mac-home.png', alt: 'XPlayer on macOS — channel grid' },
      { src: '/screenshots/mac-player.png', alt: 'XPlayer on macOS — live playback' },
      { src: '/screenshots/mac-groups-en.png', alt: 'XPlayer on macOS — channel groups' },
    ],
  },
  privacy: {
    title: 'Privacy Policy',
    lastUpdated: 'Last updated December 24, 2026',
    summary:
      'Short version: XPlayer is a local-first player. It has no account, no ads, no tracking, and no analytics server. Your data stays on your device (and optionally in your own private Apple iCloud container if you enable iCloud Sync).',
    sections: [
      { h: 'No account, no tracking', p: 'XPlayer does not require an account and does not collect, sell or share personal data. There is no advertising SDK and no analytics server operated by us.' },
      { h: 'Data on your device & optional iCloud Sync', p: 'Your playlists, favorites and settings are stored locally on your device. If you optionally use XPlayer Pro iCloud Sync on Apple devices, encrypted configuration snapshots (playlist links, favorites, and settings) are stored only in your personal Apple iCloud account; XPlayer operates no sync server and cannot access your iCloud data.' },
      { h: 'Network requests', p: 'XPlayer connects to the playlist, guide and streaming servers you choose. Community builds can also check GitHub for updates. These servers can see your IP address.' },
      { h: 'Apple purchases', p: 'In App Store builds, Apple processes payments and provides signed entitlement information through StoreKit. XPlayer checks it on your device. XPlayer has no billing server. Programme keywords you follow are stored on this device.' },
      { h: 'Local network (phone-to-TV)', p: 'The optional phone-to-TV remote uses local network (mDNS/Bonjour) discovery and stays within your own network. Nothing is sent to us.' },
      { h: 'Children', p: 'XPlayer is a general-purpose player and is not directed at children. Channel content comes from third-party sources you choose to add.' },
      { h: 'Contact', p: 'Questions about privacy? Open an issue on our GitHub repository.' },
    ],
  },
  terms: {
    title: 'Terms of Use',
    lastUpdated: `Last updated: ${LAST_UPDATED}`,
    sections: [
      { h: 'What XPlayer is', p: 'XPlayer is a media player. It does not host, provide, control or curate any channel or stream. It plays the playlists and streams that you choose to add.' },
      { h: 'Content sources', p: 'The App Store version includes no built-in channels and only plays playlists you import. In non-store community builds, optional "recommended sources" only aggregate publicly available links from open-source projects (such as iptv-org). XPlayer is not affiliated with, and does not endorse, any channel or content provider. Channel availability and legality are determined by those third parties, not by XPlayer.' },
      { h: 'Your responsibility', p: 'You are responsible for ensuring that your use of any source or stream complies with applicable laws and the rights of content owners in your region. Do not use XPlayer to access content you are not authorized to access.' },
      { h: 'No warranty', p: 'XPlayer is provided "as is", without warranty of any kind. Streams may be unavailable, change, or stop working at any time. We are not liable for any loss arising from use of the app.' },
      { h: 'Open source', p: 'XPlayer is open-source software released under the MIT License. You may use, modify and distribute it under that license.' },
      { h: 'Takedown & contact', p: 'If you are a rights holder and believe an optional preset in a community build links to infringing content, open an issue and we will remove it. Note that streams themselves are hosted by third parties, not by XPlayer.' },
    ],
  },
  support: {
    title: 'Support',
    lastUpdated: `Last updated: ${LAST_UPDATED}`,
    intro: 'Need help or want to report a problem? Here is the fastest way.',
    sections: [
      { h: 'Report a bug / request a feature', p: 'Open an issue on GitHub using the bug / feature templates. Please include your platform, app version and steps to reproduce.' },
      { h: 'A channel won’t play', p: 'Single channels often fail because the upstream source is dead — not the app. Try the "test" button (top-right) to filter dead channels, or switch to another M3U source.' },
      { h: 'Add your own source', p: 'Open the side drawer → Playlists → add a playlist, then paste any M3U / M3U8 URL or pick a local file.' },
    ],
    contact: {
      h: 'Contact us',
      p: 'Have a question or need help? Email us directly — we usually reply within a day or two. You can also open a GitHub issue.',
      email: 'sunxiaoyes@outlook.com',
      github: 'https://github.com/TNT-Likely/xplayer/issues',
      githubLabel: 'GitHub issues',
    },
  },
  footer: {
    license: 'MIT Licensed',
    builtWith: 'Built with Flutter',
    note: 'XPlayer is a player only; channel content comes from third-party sources you choose to add.',
  },
};

// 中文文案(与 en 同结构)。
const zh: typeof en = {
  site: {
    brand: 'XPlayer',
    tagline: '免费、开源的跨平台 IPTV / M3U 播放器。',
    repo: REPO,
    releases: RELEASES,
    appStore: APPSTORE,
    langSwitchHref: '/',
    langSwitchLabel: 'English',
  },
  nav: { home: '首页', privacy: '隐私政策', terms: '用户协议', support: '支持' },
  index: {
    heroTitle: '随时随地,在任意设备上看 IPTV。',
    heroSubtitle:
      'XPlayer 是一个免费、开源的 IPTV / M3U 播放器。导入你自己的 M3U / M3U8 播放列表与 XMLTV 节目单 —— 支持频道分组、搜索、收藏，以及 iPhone / Mac 与 Android TV / Windows / Linux 之间的局域网同步与手机推送链接到 TV。',
    ctaAppStore: 'App Store 下载',
    ctaDownload: '其它平台',
    ctaGithub: 'GitHub',
    platforms: 'Android(手机 / 平板 / TV)· iOS / iPad · macOS · Windows · Linux',
    appStoreNote:
      'App Store 版（iPhone、iPad、Mac）：国区及全球 App Store 均可下载 —— 纯播放器，不含内置电视频道，需自行导入 M3U / M3U8 播放列表。',
    availabilityNote:
      'Android、Android TV、Windows 与 Linux 版本可在 GitHub Releases 下载，保留可选公开源。',
    featuresTitle: '特性',
    features: [
      {
        h: '📺 自带 M3U / M3U8 源',
        p: '导入任意 M3U / M3U8 网络链接或本地文件。App Store 版为纯播放器，不内置频道；GitHub Releases 版本另含可选公开源。',
      },
      {
        h: '🔁 跨端局域网同步',
        p: '在 iPhone 或 Mac 上整理播放列表，同一 Wi-Fi 下将列表、收藏、代理与设置同步到 Android TV、Windows 或 Linux，支持逐项预览勾选。',
      },
      {
        h: '📱 手机远程推送链接到 TV',
        p: '在手机上粘贴长串 M3U 或 XMLTV 地址，实时发送到同一局域网内的 Android TV，告别遥控器逐字输入。',
      },
      {
        h: '🔎 分组、搜索与收藏',
        p: '按分组筛选、按名称即时搜索，并一键收藏常看频道，频道再多也能快速找到。',
      },
      {
        h: '🗓️ XMLTV 节目单与 Apple Pro',
        p: '支持 XMLTV 节目单；App Store 版另提供可选 XPlayer Pro（iCloud 多快照备份与选择性恢复、DLNA 投屏、节目关键词追踪）。',
      },
      {
        h: '🖥️ 全平台',
        p: '一套代码覆盖 iPhone / iPad、macOS、Android（含平板 / TV）、Windows、Linux。',
      },
    ],
    shotsTitle: '应用截图',
    shots: [
      { src: '/screenshots/home.png', alt: 'XPlayer 频道网格', caption: '浏览、分组与搜索频道' },
      { src: '/screenshots/player.png', alt: 'XPlayer 播放直播频道', caption: '简洁控制的直播播放' },
      { src: '/screenshots/search-zh.png', alt: 'XPlayer 频道搜索', caption: '按名称即时搜索' },
      { src: '/screenshots/groups-zh.png', alt: 'XPlayer 频道分组', caption: '一键直达任意分组' },
      { src: '/screenshots/remote-zh.png', alt: 'XPlayer 手机遥控 TV', caption: '手机打字,发送到 TV' },
    ],
    shotsMoreTitle: 'iPad 与 macOS 截图',
    shotsMore: [
      { src: '/screenshots/ipad-home.png', alt: 'iPad 频道网格' },
      { src: '/screenshots/ipad-player.png', alt: 'iPad 直播播放' },
      { src: '/screenshots/ipad-groups-zh.png', alt: 'iPad 频道分组' },
      { src: '/screenshots/mac-home.png', alt: 'macOS 频道网格' },
      { src: '/screenshots/mac-player.png', alt: 'macOS 直播播放' },
      { src: '/screenshots/mac-groups-zh.png', alt: 'macOS 频道分组' },
    ],

  },
  privacy: {
    title: '隐私政策',
    lastUpdated: '最后更新于 2026 年 12 月 24 日',
    summary:
      '一句话：XPlayer 是本地优先的播放器，没有账号、没有广告、没有追踪、也没有我们运营的分析服务器。你的数据留在你自己的设备上（如主动开启 iCloud 同步，则仅存于你个人的 Apple iCloud 私有空间）。',
    sections: [
      { h: '没有账号，没有追踪', p: 'XPlayer 无需注册账号，不收集、不出售、不分享个人数据；不含广告 SDK，也没有我们运营的分析服务器。' },
      { h: '本机数据与可选 iCloud 同步', p: '播放列表、收藏、设置等默认仅保存在本地设备。如你在 Apple 设备上主动开启 XPlayer Pro 的 iCloud 同步，配置快照（播放列表地址、收藏与偏好设置）仅保存在你个人的 Apple iCloud 私有容器中；XPlayer 不设同步服务器，也无法访问你的 iCloud 数据。' },
      { h: '网络请求', p: 'XPlayer 会连接你选用的播放列表、节目单和视频服务器。社区版还可连接 GitHub 检查更新。这些服务器可以看到你的 IP 地址。' },
      { h: 'Apple 购买记录', p: 'App Store 版本由 Apple 处理付款，并通过 StoreKit 提供签名的购买权益。XPlayer 在设备上验证权益，节目追踪关键词也保存在本机。' },
      { h: '局域网(手机遥控 TV)', p: '可选的"手机遥控 TV"通过局域网(mDNS/Bonjour)发现设备,数据只在你自己的网络内流转,不会发送给我们。' },
      { h: '未成年人', p: 'XPlayer 是通用播放器,并非面向未成年人;频道内容来自你自行添加的第三方源。' },
      { h: '联系我们', p: '有隐私相关问题?请在我们的 GitHub 仓库提 issue。' },
    ],
  },
  terms: {
    title: '用户协议',
    lastUpdated: `最后更新:${LAST_UPDATED}`,
    sections: [
      { h: 'XPlayer 是什么', p: 'XPlayer 是一个媒体播放器。它不托管、不提供、不控制、也不编辑任何频道或直播流,只播放你自行添加的播放列表与流。' },
      { h: '内容来源', p: 'App Store 版本不含任何内置频道，仅播放你自行导入的列表。非商店社区版的可选「推荐源」只是聚合开源项目（如 iptv-org）中公开的链接。XPlayer 与任何频道或内容提供方无关联、不背书。频道是否可用、是否合法，由这些第三方决定，与 XPlayer 无关。' },
      { h: '你的责任', p: '你需自行确保对任何源或流的使用符合你所在地区的法律法规及内容版权方的权利。请勿使用 XPlayer 访问你无权访问的内容。' },
      { h: '免责声明', p: 'XPlayer 按「现状」提供,不作任何明示或默示担保。直播流可能随时不可用、变更或失效。我们不对因使用本应用产生的任何损失负责。' },
      { h: '开源协议', p: 'XPlayer 是基于 MIT 协议发布的开源软件,你可在该协议下使用、修改与分发。' },
      { h: '投诉与联系', p: '若你是权利人，认为社区版的可选预置源指向了侵权内容，请提 issue，我们会移除相应项。请注意：直播流本身由第三方托管，而非 XPlayer。' },
    ],
  },
  support: {
    title: '支持',
    lastUpdated: `最后更新:${LAST_UPDATED}`,
    intro: '需要帮助或想反馈问题?这是最快的方式。',
    sections: [
      { h: '反馈 Bug / 提功能建议', p: '在 GitHub 用 Bug / 功能模板提 issue,请附上平台、App 版本和复现步骤。' },
      { h: '某个频道打不开', p: '个别频道打不开多是上游源失效，不是 App 的问题。可用右上角「测速」筛掉死频道，或更换其他 M3U 播放源。' },
      { h: '添加自己的源', p: '打开侧边栏 → 播放列表 → 添加,然后粘贴任意 M3U / M3U8 网址或选择本地文件。' },
    ],
    contact: {
      h: '联系我们',
      p: '有问题或需要帮助?可直接发邮件给我们,通常 1~2 天内回复;也可以在 GitHub 提 issue。',
      email: 'sunxiaoyes@outlook.com',
      github: 'https://github.com/TNT-Likely/xplayer/issues',
      githubLabel: 'GitHub issues',
    },
  },
  footer: {
    license: 'MIT 协议',
    builtWith: '由 Flutter 构建',
    note: 'XPlayer 仅为播放器;频道内容来自你自行添加的第三方源。',
  },
};

export function t(locale: Locale) {
  return locale === 'zh' ? zh : en;
}
