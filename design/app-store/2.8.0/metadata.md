# XPlayer 2.8.0 · App Store 元数据、审核备注与提审清单

本文件用于 iOS / iPadOS / macOS `2.8.0`（或后续接替被拒 `2.7.1` 草稿的新版本）的 App Store Connect 上架填写，所有文案均已按苹果字符上限核验，可直接复制粘贴。

> [!WARNING]
> **必须核查中文应用名称！**
> 2026-12-24 审计线上 App Store Connect 发现，2026-12-18 被拒的 iOS `2.7.1`（build 68）草稿将 `appInfo` 的 `zh-Hans` 名称改为了 `XPlayer - Video Player`。提审前务必将简体中文应用名称恢复为线上 `2.7.0` 正在使用的 **`XPlayer - IPTV 播放器`**。

---

## 字符长度核验总览

| 字段 | 苹果上限 | 简体中文（`zh-Hans`）实测 | 英语美国（`en-US`）实测 |
| --- | ---: | ---: | ---: |
| App Name | 30 | 18 | 21 |
| Subtitle | 30 | 20 | 29 |
| Promotional Text | 170 | 107 | 154 |
| Keywords | 100 | 69 | 91 |
| Description | 4000 | 1512 | 3412 |
| What's New | 4000 | 459 | 1251 |
| App Review Notes | 4000 | — | 3495 |

---

## 1. 简体中文（`zh-Hans`）· iOS & macOS

### 应用名称（App Name · 18 / 30）

```text
XPlayer - IPTV 播放器
```

### 副标题（Subtitle · 20 / 30）

```text
导入自有 M3U · 跨端同步电视与电脑
```

### 宣传文本（Promotional Text · 107 / 170）

```text
纯播放器，不含内置频道，导入自有 M3U/M3U8 或一键加载示例源即刻播放。支持 iPhone/Mac 与 Android TV、Windows 跨端同步，升级 Pro 解锁 iCloud 多版本快照与节目追踪。
```

### 关键词（Keywords · 69 / 100）

```text
IPTV,M3U,M3U8,直播,电视,播放器,EPG,XMLTV,DLNA,投屏,局域网同步,Android TV,跨设备,iCloud
```

### 应用描述（Description）

```text
【重要说明】XPlayer 是一款纯净的本地/网络播放列表播放器，不内置、不提供、也不托管任何电视频道、直播源或视听内容。使用前请导入您自有的 M3U / M3U8 播放列表，或在空状态页一键加载内置开源演示源体验播放效果。

专为多设备家庭打造的现代 IPTV 播放器：在手机或 Mac 上轻松整理播放列表，一键同步或推送至客厅电视与桌面电脑，无需再用电视遥控器逐字输入冗长的 M3U 链接。

【永久免费的核心播放能力】
• 多方式导入播放列表：支持 URL 订阅、本地文件导入、剪贴板粘贴链接，以及首次打开一键体验示例播放列表
• 流畅播放与广泛兼容：适配常见直播流协议与音视频格式，提供清晰克制的播放控制界面
• 频道管理：支持频道分组浏览、列表内频道搜索与常用频道收藏
• 基础节目单（XMLTV EPG）：导入自定义 XMLTV 后即可查看当前与后续节目信息
• 贴心播放体验：支持启动自动刷新播放列表、退出播放自动切入应用内小窗继续观看
• 局域网与投屏发现：免费提供局域网同步预览、本机远程输入接收，以及本地 DLNA 投屏设备发现

【真正的全平台跨端体验】
XPlayer 覆盖 iPhone、iPad、Mac，以及 Android TV、Windows 与 Linux。在 iPhone 或 Mac 上完成源管理与配置，通过局域网即可直接同步或远程推送到客厅的 Android TV 与桌面电脑，让所有设备随时保持一致。

【可选升级：XPlayer Pro】
XPlayer Pro 解锁 XPlayer 自研的跨设备工作流、配置版本管理与节目追踪能力（所有付费方案权益完全一致，均无需注册账号，通过 Apple App Store / StoreKit 2 管理）：
1. iCloud 多设备配置快照与选择性恢复：将播放列表、分组、收藏、EPG 与偏好打包为可追溯的多版本快照，在多台 Apple 设备间随时查阅历史版本并按需选择恢复项（依托 Apple 系统 iCloud 传输，Pro 解锁的是 XPlayer 的快照打包、版本历史与选择性恢复工作流）
2. 局域网配置同步应用：将完整播放列表与配置经局域网一键应用至 Android TV、Windows、Linux 及其他 Apple 设备（同步预览继续免费）
3. 手机到电视远程推源：直接从 iPhone、iPad 或 Mac 向同一局域网内的电视/电脑端 XPlayer 推送播放列表链接与文本（接收端继续免费）
4. DLNA 投屏播放：将直播流投送至同一局域网内支持 DLNA 的智能电视或媒体渲染器（设备发现继续免费）
5. 节目工作台（Guide Studio）：跨多个播放列表全局检索频道、按节目名查找正在播与即将播出的 XMLTV 节目，并保存关键词持续追踪最新匹配场次

【老用户权益说明】
在 2.8.0 之前已安装使用 XPlayer 的老用户，升级后将继续保留局域网同步应用、远程推源与 DLNA 投屏的既有使用权益，无需额外付费。

【订阅与买断说明】
• 提供月度订阅（¥6/月）、年度订阅（¥22/年）及一次买断永久版（¥30），三种方案解锁完全相同的 Pro 权益。实际价格以 App Store 商店显示为准。
• 确认购买后将通过您的 Apple ID 账户扣款。订阅方案会在当前周期结束前 24 小时内自动续订，您可随时在系统「设置 > Apple ID > 订阅」中管理或取消续订。
• 隐私政策与使用条款可在应用内「XPlayer Pro」页面及官网 xplayer.beejz.com 查阅。
```

### 此版本的新增内容（What's New）

```text
• 更顺畅的首次体验：无列表空状态新增「一键加载示例源」与「粘贴剪贴板链接导入」，打开即可快速测试播放或导入自有 M3U
• iCloud 多版本快照与选择性恢复（Pro）：在 Apple 设备间创建配置版本快照，支持查看历史记录并按需选择性恢复播放列表、收藏或设置
• 节目工作台与关键词追踪（Pro）：新增跨列表频道检索、按节目名查找直播/预告，以及保存关键词持续追踪匹配场次
• 新增 XPlayer Pro 会员方案：支持月度、年度与一次买断永久版（StoreKit 2 本地校验，无需登录），完整解锁 iCloud 多端快照、局域网同步应用、远程推源、DLNA 投屏与节目工作台
• 免费基础与老用户保障：自有 M3U 导入、播放、分组、搜索、收藏、基础 XMLTV 节目单、启动自动刷新、应用内小窗、局域网同步预览、远程接收与 DLNA 发现持续免费；2.8.0 之前已安装的用户自动保留局域网同步、远程推源与 DLNA 投屏权益
• 多项 iOS / iPadOS / macOS 播放兼容性与稳定性优化
```

---

## 2. 英语（美国）（`en-US`）· iOS & macOS

### App Name (21 / 30)

```text
XPlayer - IPTV Player
```

### Subtitle (29 / 30)

```text
Bring Your M3U · Sync TV & PC
```

### Promotional Text (154 / 170)

```text
Pure M3U player—no built-in channels. Load your M3U or 1-tap sample, sync iPhone & Mac with Android TV & PC, and unlock versioned iCloud snapshots in Pro.
```

### Keywords (91 / 100)

```text
IPTV,M3U,M3U8,live TV,player,EPG,XMLTV,DLNA,cast,LAN sync,Android TV,remote,stream,playlist
```

### Description

```text
IMPORTANT: XPlayer is a pure media player and does NOT include, provide, or host any built-in TV channels, streams, or media content. Import your own M3U / M3U8 playlists, or load the built-in open-license sample playlist from the empty state to try playback right away.

Designed for multi-device households, XPlayer makes managing playlists effortless on iPhone, iPad, and Mac—and lets you sync or push them straight to Android TV, Windows, and Linux on your local network so you never have to type long M3U URLs with a TV remote again.

FREE CORE PLAYBACK & ESSENTIALS
• Flexible Playlist Import: Add M3U / M3U8 playlists via URL, local file, clipboard paste, or 1-tap sample playlist on first launch
• Smooth Live Playback: Broad stream format and protocol compatibility with clean, distraction-free controls
• Fast Organization: Channel grouping, instant in-list search, and favorites
• Basic XMLTV EPG: Attach your own XMLTV guide to view live and upcoming programme details
• Everyday Comfort: Automatic playlist refresh on startup and an in-app mini-player when exiting fullscreen playback
• Free Local Discovery & Receiver: LAN sync preview, remote input receiver mode, and DLNA renderer discovery are included free

CROSS-PLATFORM BY DESIGN
Manage channels comfortably on your iPhone, iPad, or Mac, then seamlessly connect to XPlayer running on Android TV, Windows, and Linux over local Wi-Fi.

OPTIONAL XPLAYER PRO MEMBERSHIP
XPlayer Pro unlocks XPlayer's cross-device workflow, versioned configuration management, and programme tracking tools. All Pro plans (Monthly, Annual, and One-Time Lifetime) unlock the exact same features with no account login required, verified on-device via Apple StoreKit 2:
1. Multi-Device Config Snapshots & Selective Restore (via iCloud): Bundle playlists, groups, favorites, EPG sources, and preferences into versioned snapshots, browse snapshot history, and selectively restore exactly what you need across your Apple devices
2. LAN Config Sync Apply: Apply and sync your full playlist and configuration package over Wi-Fi to Android TV, Windows, Linux, and other Apple devices (preview stays free)
3. Phone-to-TV Remote URL Push: Send playlist URLs and text directly from iPhone, iPad, or Mac to XPlayer on Android TV or desktop (receiving stays free)
4. DLNA Casting: Cast live streams to compatible DLNA smart TVs and media renderers on your local network (device discovery stays free)
5. Guide Studio — Cross-List Search & Keyword Tracking: Search channels across all imported playlists, find live and upcoming XMLTV programmes by title, and follow keywords to track matching broadcasts automatically

COMPLIMENTARY LEGACY ACCESS FOR EXISTING USERS
Users who installed XPlayer prior to version 2.8.0 retain complimentary grandfathered access to LAN sync apply, phone-to-TV remote URL push, and DLNA casting.

SUBSCRIPTION & PURCHASE TERMS
• Choose Monthly, Annual, or One-Time Lifetime access—every option unlocks the complete Pro feature set. Prices are shown in your local currency inside the App Store.
• Payment is charged to your Apple ID account at confirmation of purchase. Subscriptions renew automatically unless canceled at least 24 hours before the end of the current period. Manage or cancel anytime in Settings > Apple ID > Subscriptions.
• Privacy Policy and Terms of Use are available inside the XPlayer Pro screen and at https://xplayer.beejz.com.
```

### What's New (`whatsNew`)

```text
• Faster First Launch: The empty state now offers 1-tap sample playlist loading and direct clipboard URL import so you can test playback or paste your own M3U immediately.
• Multi-Device Config Snapshots & Selective Restore (Pro): Save versioned configuration snapshots via iCloud across your Apple devices, browse snapshot history, and selectively restore playlists, favorites, or settings.
• Guide Studio & Programme Keyword Tracking (Pro): Search channels across multiple playlists, browse live and upcoming XMLTV programmes, and follow title keywords to surface matching broadcasts automatically.
• XPlayer Pro Membership: Optional Monthly, Annual, and One-Time Lifetime plans via StoreKit 2 (no login required) unlocking iCloud multi-snapshot workflow, LAN config sync apply, Phone-to-TV remote URL push, DLNA casting, and Guide Studio.
• Free Baseline & Legacy Grandfathering: Core M3U playback, grouping, search, favorites, basic XMLTV EPG, startup auto-refresh, in-app mini-player, LAN sync preview, remote receiver, and DLNA discovery remain free; users upgrading from versions before 2.8.0 keep legacy access to LAN sync apply, remote push, and DLNA casting.
• Playback compatibility and stability improvements across iOS, iPadOS, and macOS.
```

---

## 3. App Review Notes（完整英文审核备注 · 可直接粘贴）

> 下方正文严格控制在 4000 字符以内（实测 3495 字符），可直接整段粘贴到 App Store Connect 的 `Review Notes` 字段。

```text
OVERVIEW & CONTENT POLICY
XPlayer is a pure Bring-Your-Own-Playlist (M3U/M3U8) media player. It does not bundle, host, or supply any copyrighted TV channels or streaming services, and requires no user account or login.

1. QUICK DEMO PLAYBACK (TWO OPTIONS — NO LOGIN REQUIRED)
• Option A (1-Tap Empty State): On a fresh install, tap "Load Sample Playlist" right on the empty home screen (you can also test direct clipboard URL import via the "Paste URL" action). This loads an open-license Big Buck Bunny demo stream together with a rolling fictional XMLTV programme guide.
• Option B (Manual URL Import): Open Playlist Management -> Add Playlist URL and enter:
  https://xplayer.beejz.com/sample-guide.m3u
  Its url-tvg header automatically references https://xplayer.beejz.com/sample-guide.xml.

2. FREE BASELINE VERIFICATION (WITHOUT PURCHASING PRO)
Without purchasing any in-app purchase, please confirm that all core features work freely:
• M3U/M3U8 import (URL, local file, clipboard paste, and 1-tap sample playlist)
• Live stream playback, channel grouping, in-list search, favorites, and basic XMLTV EPG
• Startup auto-refresh and in-app mini-player on exiting playback
• LAN sync preview, remote input receiver mode, and DLNA renderer discovery

3. TESTING XPLAYER PRO (STOREKIT 2 — ALL 3 IAPs ALREADY APPROVED)
Open Sidebar -> XPlayer Pro (or tap any Pro entry point) to view Monthly (com.tntlikely.xplayer.pro.monthly), Annual (com.tntlikely.xplayer.pro.yearly), and One-Time Lifetime (com.tntlikely.xplayer.pro.lifetime) plans. All three plans unlock the exact same feature set. Transactions are verified locally on-device using StoreKit 2 with no custom backend or login.
After purchasing with a Sandbox / StoreKit test account, please verify:
1) iCloud Multi-Device Snapshots & Selective Restore: Open Cloud Backup / Snapshots -> create a versioned configuration snapshot, inspect snapshot history, and run selective restore (choose playlists, favorites, or settings).
2) LAN Config Sync Apply: Open LAN Sync -> preview works free; Pro unlocks applying configuration sync to peer XPlayer instances on the local network (Android TV, Windows, Linux, or another Apple device).
3) Phone-to-TV Remote URL Push: Open Remote Input -> receiving works free; Pro unlocks sending playlist URLs/text to another XPlayer device on the local network.
4) DLNA Casting: Open the Cast action -> discovering local DLNA renderers works free; Pro unlocks casting playback to a discovered DLNA renderer.
5) Guide Studio (Cross-List Search & Keyword Tracking): Open Sidebar -> Guide Studio -> search "Bunny" under Channels and Shows, save "Bunny" as a followed keyword, refresh EPG, and view matching live/upcoming broadcasts under Following.
Also verify "Restore Purchases" on the XPlayer Pro screen.

4. PRE-2.8.0 LEGACY USER GRANDFATHERING
Users upgrading from a version prior to 2.8.0 are automatically detected via local migration / StoreKit 2 AppTransaction (originalApplicationVersion) and retain complimentary access to LAN sync apply, remote URL push, and DLNA casting without purchasing Pro.

5. GUIDELINE 4.10 COMPLIANCE NOTE
XPlayer Pro does NOT charge users for Apple's iCloud storage or basic OS sync. Pro unlocks XPlayer's own application-level cross-device workflow suite: structured multi-snapshot packaging, snapshot version history, selective restore UI, cross-platform LAN config sync to non-Apple TV/PC clients, remote URL pushing, DLNA casting, and Guide Studio programme tracking.
```

---

## 4. 提审前必检清单（Pre-Submission Checklist）

提审新版本前，务必按顺序逐项完成并打勾确认：

- [ ] **1. 先合并 PR 到 `main` 并验证示例源可访问**
  - 确保 `feature/apple-pro-membership` 已合并至 `main`，且 Cloudflare Pages 完成自动部署，使 `sample-guide.m3u` 与 `sample-guide.xml` 正式上线（解决 `2.7.1` build 68 审核时该 URL 返回官网首页 HTML 的致命问题）。
  - 执行以下命令核验返回头部：
    ```sh
    curl -fsSL https://xplayer.beejz.com/sample-guide.m3u | head -n 5
    curl -fsSL https://xplayer.beejz.com/sample-guide.xml | head -n 5
    ```
  - 确认 `sample-guide.m3u` 首行是 **`#EXTM3U`**（绝不能是 `<!DOCTYPE html>`），且 `sample-guide.xml` 首行是 `<?xml` 或 `<tv`。

- [ ] **2. 核对 App Store Connect 解决中心（Resolution Center）历史拒审详情**
  - 打开 App Store Connect → iOS `2.7.1`（build 68，2026-12-18 提交，状态 `REJECTED` / `UNRESOLVED_ISSUES`）的 Resolution Center，逐条阅读 Apple 审核员的原始拒审理由与截图/附件。
  - 确认每一条指出过的问题都已在新构建、元数据与本页英文 `Review Notes` 中逐一回应并彻底解决。

- [ ] **3. 核查 2027-01-31 中国大陆合规 / AIGC 声明提示**
  - 检查 App Store Connect 后台关于 **`2027-01-31`** 截止的中国大陆合规 / AIGC 声明提示（以及中国大陆区 ICP 备案/上架状态），按实际情况如实完成声明（XPlayer 无生成式 AI 内容，属纯本地/网络媒体播放器），避免影响中国大陆区审核或上架状态。

- [ ] **4. 核对并恢复简体中文应用名称**
  - 在 App Store Connect → `App 信息（App Information）` 检查简体中文（`zh-Hans`）名称，确保已从被拒草稿中的 `XPlayer - Video Player` **恢复为 `XPlayer - IPTV 播放器`**；检查英语（`en-US`）名称为 `XPlayer - IPTV Player`。
  - 同步按本文件第 1、2 节更新 `zh-Hans` 与 `en-US` 的副标题、宣传文本、关键词、描述与 `What's New`。

- [ ] **5. 为新版本草稿重新关联 3 张已获批的 2.7.0 海浪创意素材**
  - 3 张海浪素材（`XPlayer-Header.png`、`XPlayer-Search-zh-Hans.png`、`XPlayer-Search-en-US.png`）已获批并于 2026-12-24 发布到线上 iOS `2.7.0`（4 个展示位均为 `ACTIVE`）。
  - **重要**：在下一版 iOS 版本草稿中，必须同样在 **`zh-Hans`** 和 **`en-US`** 两种语言下为产品页标题和搜索结果共 **4 个展示位** 关联这 3 张已获批素材，避免新版本上线后素材丢失。原件位置：[2.7.0/exports/](../2.7.0/exports/)。

- [ ] **6. 上传 6 张全新 6.5" iPhone 营销截图（`APP_IPHONE_65` · `1284 × 2778`）**
  - 截图位于 [screenshots/exports/](screenshots/exports/)，均为不透明 RGB sRGB PNG（无 Alpha 通道，含 sRGB ICC 配置文件）：
    - **`zh-Hans`**：`01-byo-m3u-zh.png`、`02-cross-device-zh.png`、`03-pro-sync-epg-zh.png`
    - **`en-US`**：`01-byo-m3u-en.png`、`02-cross-device-en.png`、`03-pro-sync-epg-en.png`
  - 同时确认 3 个已获批的 IAP 商品（`com.tntlikely.xplayer.pro.monthly` / `yearly` / `lifetime`）均保持 `APPROVED` 且在目标版本下可见可用，并核对发布方式（`MANUAL` 或 `AFTER_APPROVAL`）。
