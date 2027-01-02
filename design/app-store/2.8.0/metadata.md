# XPlayer 2.8.0 · App Store 元数据、审核备注与提审清单

本文件记录 iOS / iPadOS / macOS `2.8.0` 在 App Store Connect 实际提审的元数据（2026-12-24 首次提交 build 70；2026-12-29 iOS 补传 build 71；2027-01-02 按 Guideline 2.3.10 移除第三方平台引用并重新提审），所有文案均已按苹果字符上限核验。下文内容与后台草稿逐字一致，可直接复制粘贴。

> [!IMPORTANT]
> **简体中文应用名保持备案登记名 `XPlayer - Video Player`。**
> `appInfo` 的 `zh-Hans` 名称在 2026-12-17 为对齐 ICP 备案（`浙ICP备2025214907号-6A` 登记的 APP 名称）改成了 `XPlayer - Video Player`，会随 2.8.0 一起发布。2026-12-24 提审前经确认**保持该名称**；改回 `XPlayer - IPTV 播放器` 会与备案登记名不一致，有再次触发国区下架的风险，不要擅自改回。

---

## 字符长度核验总览

| 字段 | 苹果上限 | 简体中文（`zh-Hans`）实测 | 英语美国（`en-US`）实测 |
| --- | ---: | ---: | ---: |
| App Name | 30 | 22 | 21 |
| Subtitle | 30 | 20 | 29 |
| Promotional Text | 170 | 100 | 157 |
| Keywords | 100 | 63 | 89 |
| Description | 4000 | 1551 | 3558 |
| What's New | 4000 | 459 | 1251 |
| App Review Notes | 4000 | — | 3463 |

---

## 1. 简体中文（`zh-Hans`）· iOS & macOS

### 应用名称（App Name · 22 / 30 · 备案登记名）

```text
XPlayer - Video Player
```

### 副标题（Subtitle · 20 / 30）

```text
导入自有 M3U · 跨端同步电视与电脑
```

### 宣传文本（Promotional Text · 100 / 170）

```text
纯播放器，不含内置频道，导入自有 M3U/M3U8 或一键加载示例源即刻播放。支持 iPhone、iPad、Mac 及局域网智能电视跨设备同步，升级 Pro 解锁 iCloud 多版本快照与节目追踪。
```

### 关键词（Keywords · 63 / 100）

```text
IPTV,M3U,M3U8,直播,电视,播放器,EPG,XMLTV,DLNA,投屏,局域网同步,智能电视,跨设备,iCloud
```

### 应用描述（Description）

```text
【重要说明】XPlayer 是一款纯净的本地/网络播放列表播放器，不内置、不提供、也不托管任何电视频道、直播源或视听内容。使用前请导入您自有的 M3U / M3U8 播放列表，或在空状态页一键加载内置开源演示源体验播放效果。

专为多设备家庭打造的现代 IPTV 播放器：在手机或 Mac 上轻松整理播放列表，一键同步或推送至客厅电视与桌面设备，无需再用电视遥控器逐字输入冗长的 M3U 链接。

【永久免费的核心播放能力】
• 多方式导入播放列表：支持 URL 订阅、本地文件导入、剪贴板粘贴链接，以及首次打开一键体验示例播放列表
• 流畅播放与广泛兼容：适配常见直播流协议与音视频格式，提供清晰克制的播放控制界面
• 频道管理：支持频道分组浏览、列表内频道搜索与常用频道收藏
• 基础节目单（XMLTV EPG）：导入自定义 XMLTV 后即可查看当前与后续节目信息
• 贴心播放体验：支持启动自动刷新播放列表、退出播放自动切入应用内小窗继续观看
• 局域网与投屏发现：免费提供局域网同步预览、本机远程输入接收，以及本地 DLNA 投屏设备发现

【顺畅的多设备局域网协同】
在 iPhone、iPad 或 Mac 上轻松完成源管理与配置，通过同一局域网即可直接同步或远程推送至客厅智能电视与其他安装 XPlayer 的设备，让多台设备随时保持一致。

【可选升级：XPlayer Pro】
XPlayer Pro 解锁 XPlayer 自研的跨设备工作流、配置版本管理与节目追踪能力（所有付费方案权益完全一致，均无需注册账号，通过 Apple App Store / StoreKit 2 管理）：
1. iCloud 多设备配置快照与选择性恢复：将播放列表、分组、收藏、EPG 与偏好打包为可追溯的多版本快照，在多台 Apple 设备间随时查阅历史版本并按需选择恢复项（依托 Apple 系统 iCloud 传输，Pro 解锁的是 XPlayer 的快照打包、版本历史与选择性恢复工作流）
2. 局域网配置同步应用：将完整播放列表与配置经局域网一键应用至同一 Wi-Fi 下的智能电视、Mac 及其他支持局域网同步的设备（同步预览继续免费）
3. 手机到电视远程推源：直接从 iPhone、iPad 或 Mac 向同一局域网内的电视或桌面端 XPlayer 推送播放列表链接与文本（接收端继续免费）
4. DLNA 投屏播放：将直播流投送至同一局域网内支持 DLNA 的智能电视或媒体渲染器（设备发现继续免费）
5. 节目工作台（Guide Studio）：跨多个播放列表全局检索频道、按节目名查找正在播与即将播出的 XMLTV 节目，并保存关键词持续追踪最新匹配场次

【老用户权益说明】
在 2.8.0 之前已安装使用 XPlayer 的老用户，升级后将继续保留局域网同步应用、远程推源与 DLNA 投屏的既有使用权益，无需额外付费。

【订阅与买断说明】
• 提供月度订阅（¥6/月）、年度订阅（¥22/年）及一次买断永久版（¥30），三种方案解锁完全相同的 Pro 权益。实际价格以 App Store 商店显示为准。
• 确认购买后将通过您的 Apple ID 账户扣款。订阅方案会在当前周期结束前 24 小时内自动续订，您可随时在系统「设置 > Apple ID > 订阅」中管理或取消续订。
• 隐私政策与使用条款可在应用内「XPlayer Pro」页面及官网 xplayer.beejz.com 查阅。

Terms of Use (EULA): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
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

### Promotional Text (157 / 170)

```text
Pure M3U player—no built-in channels. Load your M3U or 1-tap sample, sync across iPhone, iPad, Mac & local TVs, and unlock versioned iCloud snapshots in Pro.
```

### Keywords (89 / 100)

```text
IPTV,M3U,M3U8,live TV,player,EPG,XMLTV,DLNA,cast,LAN sync,smart TV,remote,stream,playlist
```

### Description

```text
IMPORTANT: XPlayer is a pure media player and does NOT include, provide, or host any built-in TV channels, streams, or media content. Import your own M3U / M3U8 playlists, or load the built-in open-license sample playlist from the empty state to try playback right away.

Designed for multi-device households, XPlayer makes managing playlists effortless on iPhone, iPad, and Mac—and lets you sync or push them straight to compatible smart TVs and other XPlayer devices on your local network so you never have to type long M3U URLs with a TV remote again.

FREE CORE PLAYBACK & ESSENTIALS
• Flexible Playlist Import: Add M3U / M3U8 playlists via URL, local file, clipboard paste, or 1-tap sample playlist on first launch
• Smooth Live Playback: Broad stream format and protocol compatibility with clean, distraction-free controls
• Fast Organization: Channel grouping, instant in-list search, and favorites
• Basic XMLTV EPG: Attach your own XMLTV guide to view live and upcoming programme details
• Everyday Comfort: Automatic playlist refresh on startup and an in-app mini-player when exiting fullscreen playback
• Free Local Discovery & Receiver: LAN sync preview, remote input receiver mode, and DLNA renderer discovery are included free

MULTI-DEVICE LOCAL NETWORK SYNC
Manage channels comfortably on your iPhone, iPad, or Mac, then seamlessly sync or push your setup to compatible smart TVs and other XPlayer devices over local Wi-Fi.

OPTIONAL XPLAYER PRO MEMBERSHIP
XPlayer Pro unlocks XPlayer's cross-device workflow, versioned configuration management, and programme tracking tools. All Pro plans (Monthly, Annual, and One-Time Lifetime) unlock the exact same features with no account login required, verified on-device via Apple StoreKit 2:
1. Multi-Device Config Snapshots & Selective Restore (via iCloud): Bundle playlists, groups, favorites, EPG sources, and preferences into versioned snapshots, browse snapshot history, and selectively restore exactly what you need across your Apple devices
2. LAN Config Sync Apply: Apply and sync your full playlist and configuration package over Wi-Fi to your other iPhone, iPad, Mac, and local network XPlayer devices (preview stays free)
3. Phone-to-TV Remote URL Push: Send playlist URLs and text directly from iPhone, iPad, or Mac to XPlayer on your TV or Mac over local Wi-Fi (receiving stays free)
4. DLNA Casting: Cast live streams to compatible DLNA smart TVs and media renderers on your local network (device discovery stays free)
5. Guide Studio — Cross-List Search & Keyword Tracking: Search channels across all imported playlists, find live and upcoming XMLTV programmes by title, and follow keywords to track matching broadcasts automatically

COMPLIMENTARY LEGACY ACCESS FOR EXISTING USERS
Users who installed XPlayer prior to version 2.8.0 retain complimentary grandfathered access to LAN sync apply, phone-to-TV remote URL push, and DLNA casting.

SUBSCRIPTION & PURCHASE TERMS
• Choose Monthly, Annual, or One-Time Lifetime access—every option unlocks the complete Pro feature set. Prices are shown in your local currency inside the App Store.
• Payment is charged to your Apple ID account at confirmation of purchase. Subscriptions renew automatically unless canceled at least 24 hours before the end of the current period. Manage or cancel anytime in Settings > Apple ID > Subscriptions.
• Privacy Policy and Terms of Use are available inside the XPlayer Pro screen and at https://xplayer.beejz.com.

Terms of Use (EULA): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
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

## 3. App Review Notes（实际提审的英文审核备注 · 3463 字符）

> 订阅类应用的描述里必须带 Terms of Use (EULA) 链接（2.7.1 曾因缺失被拒）；末尾一段是对上次「启动后崩溃」拒审的如实说明。

```text
XPlayer is a Bring-Your-Own-Playlist (M3U/M3U8) player. It does not bundle, host, or sell any TV channels or streaming services, and requires no account or login. This build (2.8.0) contains every XPlayer Pro feature described below. The demo playlist URL in these notes serves a valid M3U file with a rolling fictional XMLTV guide.

1. QUICK DEMO PLAYBACK (NO LOGIN)
• Option A (1 tap): On a fresh install, tap "Load Sample Playlist" on the empty home screen. It imports two openly licensed sample streams (Big Buck Bunny, Tears of Steel) and their guide.
• Option B (manual URL): Open the sidebar, tap the + (Add Playlist) button in the playlist section and paste:
https://xplayer.beejz.com/sample-guide.m3u
Its header references https://xplayer.beejz.com/sample-guide.xml.

2. FREE BASELINE (NO PURCHASE NEEDED)
Playlist import (URL, local file, clipboard paste, 1-tap sample), playback, channel grouping, in-list search, favorites, basic XMLTV EPG, startup auto-refresh, in-app mini-player, LAN Sync preview, Remote Input receiving, and DLNA renderer discovery all work without a purchase.

3. XPLAYER PRO (STOREKIT 2 - ALL 3 PRODUCTS ALREADY APPROVED)
Open Sidebar -> XPlayer Pro. Monthly (com.tntlikely.xplayer.pro.monthly) and Yearly (com.tntlikely.xplayer.pro.yearly) are auto-renewable subscriptions at the same level; Lifetime (com.tntlikely.xplayer.pro.lifetime) is a non-consumable. All three unlock the same features. The screen shows the price, "Restore purchases", "Terms of Use" (Apple standard EULA) and "Privacy Policy". Purchases are verified on-device by StoreKit 2; there is no backend or login.
With a Sandbox account, after purchasing, please verify:
1) Cloud Snapshots: Sidebar -> Cloud Snapshots -> save a snapshot of playlists, favorites, tracked keywords and settings, browse its history, and selectively restore items. Needs an iCloud account signed in on the device.
2) LAN Sync: Sidebar -> LAN Sync -> previewing another device's configuration is free; "Apply" (syncing it to this device) needs Pro.
3) Remote Input: Sidebar -> Remote Input -> receiving is free; sending a playlist URL or text to another XPlayer device needs Pro.
4) Cast: in the player, tap "Cast" -> discovering DLNA renderers is free; starting casting needs Pro.
5) Guide Studio: Sidebar -> Guide Studio -> "Channels" searches across all playlists; in "Shows" search "Bunny" and follow the keyword; "Following" lists matching broadcasts.

4. LEGACY USERS
Users who installed XPlayer before 2.8.0 are detected locally (StoreKit 2 AppTransaction originalApplicationVersion and a local migration flag) and keep LAN Sync apply, Remote Input sending and Cast without purchasing.

5. GUIDELINE 4.10 NOTE
XPlayer Pro does not charge for Apple iCloud storage or OS features. Pro unlocks XPlayer's own cross-device workflow: snapshot packaging, version history and selective restore UI, LAN config sync across local network devices, remote URL push, DLNA casting, and Guide Studio tracking. iCloud key-value storage is only a transport.

NOTE ON PREVIOUS REJECTIONS (GUIDELINE 2.3.10 & LOCALIZATION)
1) Per Guideline 2.3.10, we removed all third-party platform references (Android, Windows, Linux) from the App Store description, promotional text, keywords, and screenshots across both en-US and zh-Hans localizations.
2) On iOS, build 71 also resolved the earlier permission prompt localization issue so the app UI and system permission prompts match the device language.
```

---

## 4. 提审执行记录（2026-12-24）

- [x] **合并 PR 到 `main` 并验证示例源**：[PR #60](https://github.com/TNT-Likely/xplayer/pull/60) 与 [PR #61](https://github.com/TNT-Likely/xplayer/pull/61) 已合并；线上 `sample-guide.m3u` 首行 `#EXTM3U`，`sample-guide.xml` 返回合法 XMLTV，两者频道 id 一致（`Big Buck Bunny` / `Tears of Steel`）。
- [x] **被拒原文**：① 描述缺 Terms of Use (EULA) 链接；② 「App 启动后崩溃」（自动消息，无附件）。崩溃未能复现（该二进制与线上 2.7.0 同代码，后者近 90 天零崩溃）；已在 iOS 26.5 的 iPhone / iPad 模拟器与 macOS 上按审核路径回归。
- [x] **合规声明**：`2027-01-31` 是账号级通用横幅；XPlayer 的安全评估与 AIGC 申报均为「否」且 Active，ICP 备案号已存入，无需操作。
- [x] **简体中文应用名**：保持备案登记名 `XPlayer - Video Player`（见文首说明）。
- [x] **描述含 EULA 链接**：两端 `zh-Hans` / `en-US` 均已写入。
- [x] **签名**：App ID 启用 iCloud（键值存储），重新生成 iOS / macOS 分发描述文件并更新 CI secrets 后，build 70 上传成功并挂到两端 2.8.0。
- [x] **6.5" 截图与创意素材**：两个语言各 3 张新图已替换旧的 `6.5-*`；iOS 两个语言均已关联已过审的海浪标题图与搜索结果图。
- [x] **提交**：两端送审单已于 2026-12-24 14:56 UTC 提交（`WAITING_FOR_REVIEW`），发布方式为过审自动发布。

### 2027-01-02 Guideline 2.3.10 修订重提

- [x] **被拒原因**：iOS `2.8.0`（build 71，iPad Air 11-inch M3 实测）因 Guideline 2.3.10 被拒，要求从商店描述中移除 Android 引用。
- [x] **同步清理范围**：移除 iOS 与 macOS 两端 `zh-Hans` / `en-US` 的 `description`、`promotionalText`、`keywords` 及 iOS 6.5" 第 2 张截图（`02-cross-device-zh.png` / `02-cross-device-en.png`）中全部 `Android / Android TV / Windows / Linux` 第三方平台字样，并更新审核备注；简体中文应用名继续保持备案登记名 `XPlayer - Video Player`。
- [x] **重新提交**：iOS（build 71，送审单 `2778fa21-1714-4fd0-aa68-4827345356d4`）于 2027-01-02 15:28 UTC 重新提交，macOS（build 70，撤回旧送审单后新建 `80e693f9-b8d6-4144-9f46-9ab89f438169`）于 2027-01-02 15:29 UTC 重新提交，两端均为 `WAITING_FOR_REVIEW` 且保持过审自动发布。
