/// URL 相关工具。
library;

/// 商店包（Store Build）首启示例测试源地址（2 个公开演示流 + 滚动 EPG）。
const String kSampleGuidePlaylistUrl =
    'https://xplayer.beejz.com/sample-guide.m3u';

/// 判断一个流地址的 host 是否为 IPv6 字面量。
///
/// 标准 IPv6 URL 形如 `http://[2409:8087::1]:8080/live.m3u8`,
/// `Uri.parse` 解析后 host 去掉方括号、保留冒号(如 `2409:8087::1`),
/// 因此用 host 是否含 `:` 判定即可。解析失败或为域名/IPv4 时返回 false。
bool isIpv6Url(String? url) {
  if (url == null || url.isEmpty) return false;
  try {
    final host = Uri.parse(url.trim()).host;
    // IPv6 字面量的 host 含冒号;域名 / IPv4 不含冒号。
    return host.contains(':');
  } catch (_) {
    return false;
  }
}

String _trimUrlDelimiters(String value) {
  var s = value.trim();
  const leading = {'<', '(', '[', '"', "'", '「', '【', '（', '《'};
  const trailing = {
    '>',
    ')',
    '"',
    "'",
    ',',
    '.',
    ';',
    ':',
    '!',
    '，',
    '。',
    '；',
    '：',
    '！',
    '）',
    '】',
    '」',
    '》',
  };
  while (s.isNotEmpty && leading.contains(s[0])) {
    s = s.substring(1);
  }
  while (s.isNotEmpty) {
    final last = s[s.length - 1];
    if (trailing.contains(last)) {
      s = s.substring(0, s.length - 1);
      continue;
    }
    // 仅当末尾 ']' 不是 IPv6 字面量的一部分时才剥离
    if (last == ']' && !s.contains('[')) {
      s = s.substring(0, s.length - 1);
      continue;
    }
    break;
  }
  return s;
}

/// 从剪贴板纯文本中提取首个合法的 `http://` 或 `https://` 链接。
///
/// 仅应在用户显式点击粘贴导入按钮后调用，避免在 init/build 中触发系统剪贴板横幅。
String? extractHttpUrlFromClipboardText(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;

  final candidates = <String>[
    trimmed,
    ...RegExp(
      r'https?://[^\s<>"\u4e00-\u9fff\u3000-\u303f\uff00-\uffef]+',
      caseSensitive: false,
    ).allMatches(trimmed).map((m) => m.group(0)!),
  ];

  for (final candidate in candidates) {
    final cleaned = _trimUrlDelimiters(candidate);
    if (cleaned.isEmpty || cleaned.contains(RegExp(r'\s'))) continue;
    final uri = Uri.tryParse(cleaned);
    if (uri == null) continue;
    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') continue;
    if (uri.host.isEmpty) continue;
    return cleaned;
  }
  return null;
}

/// 根据 M3U/M3U8 链接推断一个简洁可读的默认播放列表名称。
String suggestPlaylistNameFromUrl(String url, {String fallback = 'M3U'}) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || uri.host.isEmpty) return fallback;

  const genericStems = {
    'index',
    'playlist',
    'playlists',
    'list',
    'live',
    'tv',
    'iptv',
    'm3u',
    'm3u8',
    'channels',
    'channel',
    'get',
    'download',
    'play',
    'stream',
  };

  final segments = uri.pathSegments.where((s) => s.trim().isNotEmpty).toList();
  if (segments.isNotEmpty) {
    var last = segments.last;
    try {
      last = Uri.decodeComponent(last);
    } catch (_) {}
    final dot = last.lastIndexOf('.');
    final stem = (dot > 0 ? last.substring(0, dot) : last).trim();
    if (stem.isNotEmpty &&
        stem.length >= 2 &&
        !genericStems.contains(stem.toLowerCase())) {
      return stem.length > 40 ? stem.substring(0, 40) : stem;
    }
  }

  var host = uri.host;
  if (host.startsWith('www.') && host.length > 4) {
    host = host.substring(4);
  }
  return host.isEmpty ? fallback : host;
}
