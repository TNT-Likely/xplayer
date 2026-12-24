# XPlayer Pro 2.8.0

2.8.0 在 iPhone、iPad 和 Mac 的 App Store 版本中推出 **XPlayer Pro** 会员体系（覆盖跨设备工作流与节目工作台），同时优化空状态首次引导体验（一键加载示例源与剪贴板粘贴 URL 导入）。月度、年度和永久买断三种方案解锁完全相同的权益。Apple 商店包通过 `APPLE_MEMBERSHIP=true` 开启内购，GitHub 下载包保持社区模式。

- **商店文案、审核备注与提审清单**：[metadata.md](metadata.md)
- **6.5" 商店营销截图（中英文共 6 张）**：[screenshots/exports/](screenshots/exports/)（[渲染脚本](screenshots/render.cjs) · [排版模板](screenshots/template.html) · [SHA-256](screenshots/exports/SHA256SUMS)）

---

## 定价与商品状态

| 商店 | 月付（`monthly`） | 年付（`yearly`） | 永久买断（`lifetime`） |
| --- | ---: | ---: | ---: |
| 人民币基准 | ¥6 | ¥22 | ¥30 |
| 香港 | HK$8 | HK$22 | HK$32 |
| 台湾 | NT$30 | NT$90 | NT$120 |
| 美国 | US$0.99 | US$2.99 | US$3.99 |

- **商品 ID**：`com.tntlikely.xplayer.pro.monthly`、`com.tntlikely.xplayer.pro.yearly`（同属 `XPlayer Pro` 订阅群组、同一级别）、`com.tntlikely.xplayer.pro.lifetime`（非消耗型一次买断）。
- **审批状态**：3 个 IAP 商品均已为 **`APPROVED`**（2026-12-24 线上 App Store Connect 审计确认）。运行时价格以用户 Apple ID 所在地区商店返回的金额为准。
- **定价策略**：永久买断方案置于首位并明确标注一次买断；以人民币基准价计，买断仅比年付多 ¥8，第五次月付时累计支出与买断持平。已有订阅用户购买永久前会看到取消续订提示。
- **交易验证**：使用 StoreKit 2 在设备端验证 Apple 签名交易（支持 iOS / iPadOS 15、macOS 12 及以上），退款、到期与跨设备恢复均由 StoreKit 刷新，无需登录且不经过 XPlayer 服务器。

---

## Stage 1 权益边界（已修订）

> [!IMPORTANT]
> **Apple Guideline 4.10 合规边界**：XPlayer Pro 严格定位为 XPlayer 自研的**跨设备工作流、配置版本管理与节目追踪能力**，绝不表述为「为 iCloud 存储或系统同步付费」。iCloud 仅作为 Apple 系统级传输通道，Pro 解锁的是应用侧的多版本快照打包、历史管理与选择性恢复工作流。

### 免费基础能力（Free Baseline）

以下能力面向所有用户持续免费提供，确保未付费用户即可获得完整的自有 M3U 播放体验：

- 自有 M3U / M3U8 播放列表导入（URL、本地文件、剪贴板粘贴链接）及空状态一键加载示例源
- 直播流畅播放与广泛格式/协议兼容
- 频道分组、列表内搜索、频道收藏与基础 XMLTV 节目单（EPG）
- 启动自动刷新播放列表、退出播放进入应用内小窗播放
- 局域网同步预览、本机远程输入接收，以及本地 DLNA 设备发现

### XPlayer Pro 五项核心权益

1. **iCloud 多设备配置快照、版本历史与选择性恢复**：将播放列表、分组、收藏、EPG 与偏好打包为版本化快照，跨 Apple 设备浏览历史记录并按需选择恢复项。
2. **局域网配置同步应用（LAN Config Sync Apply）**：将完整配置通过局域网应用至 Android TV、Windows、Linux 及其他 Apple 设备（同步预览继续免费）。
3. **手机到电视远程推源（Phone-to-TV Remote URL Push）**：从 iPhone、iPad 或 Mac 向同一局域网内的电视/电脑端 XPlayer 推送播放列表 URL 与文本（接收端继续免费）。
4. **DLNA 投屏播放（DLNA Casting）**：将直播流投送至本地网络中的 DLNA 智能电视与媒体渲染器（设备发现继续免费）。
5. **节目工作台（Guide Studio）**：跨多个播放列表全局检索频道、按节目名查找直播/预告，并保存关键词持续追踪最新 XMLTV 节目单中的匹配场次。

### 2.8.0 前老用户权益保障（Grandfathering）

在 `2.8.0` 之前已安装 XPlayer 的老用户，升级后通过本地迁移状态与 StoreKit 2 `AppTransaction`（`originalApplicationVersion`）自动识别，**继续免费保留**「局域网配置同步应用」「手机到电视远程推源」与「DLNA 投屏」三项既有功能权益。

---

## 6.5" 商店营销截图（`1284 × 2778`）

新设计了 3 组中英文共 6 张 6.5" iPhone 营销截图（不透明 RGB sRGB PNG，含 sRGB ICC 配置文件，无 Alpha 通道），突出「纯 BYO 播放器定位」「手机到 Android TV / PC 跨端同步」与「Pro 多端快照及节目追踪」：

| 顺序 | 主题 | 简体中文（`zh-Hans`） | 英语美国（`en-US`） | 使用的实机截图 |
| ---: | --- | --- | --- | --- |
| 01 | 自有 M3U 播放与示例源 | [01-byo-m3u-zh.png](screenshots/exports/01-byo-m3u-zh.png) | [01-byo-m3u-en.png](screenshots/exports/01-byo-m3u-en.png) | `screenshots/player.png` 控件层 + 原创无版权 `2.7.0/source/header-art.png` 演示画面 |
| 02 | 手机传源至电视与电脑 | [02-cross-device-zh.png](screenshots/exports/02-cross-device-zh.png) | [02-cross-device-en.png](screenshots/exports/02-cross-device-en.png) | `website/public/screenshots/remote-zh.png` / `remote-en.png` |
| 03 | iCloud 多端快照与节目追踪 | [03-pro-sync-epg-zh.png](screenshots/exports/03-pro-sync-epg-zh.png) | [03-pro-sync-epg-en.png](screenshots/exports/03-pro-sync-epg-en.png) | `design/app-store/2.8.0/review/studio-following.png` |

### 重新导出截图

渲染脚本复用 `design/app-store/2.7.0` 锁定的 Playwright / Sharp 依赖与 Noto Sans SC 字体，在仓库根目录执行：

```sh
node design/app-store/2.8.0/screenshots/render.cjs
```

脚本会自动校验排版边界（无溢出、无重叠）、导出精确 `1284 × 2778` 不透明 sRGB PNG，并更新 [SHA256SUMS](screenshots/exports/SHA256SUMS)。

---

## 线上状态审计与历史记录

### 2026-12-24 线上 App Store Connect 审计

- **线上版本**：中国大陆及全球 173 个地区当前线上版本均为 `2.7.0`（iOS & macOS）。
- **IAP 商品**：`monthly`（¥6）、`yearly`（¥22）、`lifetime`（¥30）三项均已 **`APPROVED`**。
- **2.7.0 海浪创意素材**：`XPlayer-Header.png`、`XPlayer-Search-zh-Hans.png`、`XPlayer-Search-en-US.png` 三张均已 **`APPROVED`** 并于 2026-12-24 发布到线上 iOS `2.7.0`（4 个展示位均为 `ACTIVE`）；下一版提审草稿也必须在 `zh-Hans` 和 `en-US` 中全部重新关联。
- **被拒原因（Resolution Center 原文，2026-12-24 读到）**：iOS `2.7.1`（build 68，2026-12-18 提交）有两条：① App 提供自动续期订阅，但商店描述里没有 Terms of Use (EULA) 链接；② 「The app crashed after the initial launch」（自动消息，无崩溃日志附件）。build 68 的代码与线上 2.7.0 相同且后者近 90 天零崩溃，崩溃未能复现；当时草稿的审核备注仍是 Pro 会员版步骤、示例地址返回 HTML。2.8.0 已补 EULA 链接、让备注与构建一致、修复示例地址，并在 iOS 26.5 的 iPhone / iPad 模拟器与 macOS 上按审核路径回归。
- **签名**：App ID `com.tntlikely.xplayer` 于 2026-12-24 启用 iCloud（键值存储），iOS / macOS 分发描述文件已重新生成并更新 CI secrets——此前带 iCloud 权限的构建从未成功归档过。
- **提审**：两端 2.8.0（build 70）已于 2026-12-24 提交送审，过审自动发布；简体中文应用名保持备案登记名 `XPlayer - Video Player`。

### 历史测试与首轮提审验收（2026-11-27 · build 67）

- 正式构建由 `751d2e1` 生成，两端均使用构建号 67。[Apple 签名构建与上传](https://github.com/TNT-Likely/xplayer/actions/runs/45910568173)
- Flutter 回归 180 项通过；iOS `RunnerTests.testStoreKitMembershipLifecycle` 使用 [本地 StoreKit 配置](../../../ios/RunnerTests/XPlayerPro.storekit) 实际验证购买、恢复、停止续订到期、永久权益共存和退款撤权；macOS 原生编译和签名上传通过。
- Apple 已接收三张 1206 × 2622 的商品审核截图（美国商店价格）：[永久会员](review/pro-lifetime.png) · [年付](review/pro-yearly.png) · [月付](review/pro-monthly.png) · [节目追踪实测](review/studio-following.png)。
- 历史提审回执与地区价格核对见 [submission.json](submission.json)。
