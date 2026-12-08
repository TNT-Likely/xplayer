import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:xplayer/localization/app_localizations.dart';
import 'package:xplayer/presentation/screens/pro_membership.dart';
import 'package:xplayer/providers/media_provider.dart';
import 'package:xplayer/shared/components/x_dialog_shell.dart';
import 'package:xplayer/shared/components/x_text_button.dart';
import 'package:xplayer/shared/components/x_icon_button.dart';
import 'package:xplayer/shared/theme/app_tokens.dart';
import 'package:xplayer_storekit/xplayer_storekit.dart';

/// 搜索弹窗(右上角搜索图标打开)。改动即时作用于首页网格。
class ChannelSearchDialog extends StatefulWidget {
  const ChannelSearchDialog({super.key});

  @override
  State<ChannelSearchDialog> createState() => _ChannelSearchDialogState();
}

class _ChannelSearchDialogState extends State<ChannelSearchDialog> {
  late final TextEditingController _controller;
  final FocusNode _searchFocus = FocusNode(debugLabel: 'channelSearchDialog');

  @override
  void initState() {
    super.initState();
    final media = Provider.of<MediaProvider>(context, listen: false);
    _controller = TextEditingController(text: media.searchQuery);
    // TV:单行搜索框吞上/下方向键,这里拦截并移出焦点,避免"进去出不来"
    _searchFocus.onKeyEvent = (node, event) {
      if (event is KeyDownEvent || event is KeyRepeatEvent) {
        if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
          return node.focusInDirection(TraversalDirection.down)
              ? KeyEventResult.handled
              : KeyEventResult.ignored;
        }
        if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
          return node.focusInDirection(TraversalDirection.up)
              ? KeyEventResult.handled
              : KeyEventResult.ignored;
        }
      }
      return KeyEventResult.ignored;
    };
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final media = Provider.of<MediaProvider>(context);

    return XDialogShell(
      title: l.search,
      child: TextField(
        controller: _controller,
        focusNode: _searchFocus,
        autofocus: true,
        style: const TextStyle(color: AppTokens.textPrimary),
        cursorColor: AppTokens.brand,
        textInputAction: TextInputAction.search,
        onChanged: media.setSearchQuery,
        decoration: InputDecoration(
          isDense: true,
          prefixIcon:
              const Icon(Icons.search, color: AppTokens.iconSecondary),
          suffixIcon: _controller.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.clear,
                      color: AppTokens.iconSecondary),
                  onPressed: () {
                    _controller.clear();
                    media.setSearchQuery('');
                  },
                ),
          hintText: l.searchChannelsHint,
          hintStyle: const TextStyle(color: AppTokens.textTertiary),
          filled: true,
          fillColor: AppTokens.fillDefault,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusPill),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

/// 分组弹窗(右上角分组图标打开)。
class ChannelGroupDialog extends StatelessWidget {
  const ChannelGroupDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final media = Provider.of<MediaProvider>(context);
    final groups = media.availableGroups;
    final selected = media.selectedGroup;

    return XDialogShell(
      title: l.groups,
      child: SingleChildScrollView(
        child: Wrap(
          spacing: AppDimens.s8,
          runSpacing: AppDimens.s8,
          children: [
            _chip(l.allGroups, selected == null || selected.isEmpty,
                () => media.setSelectedGroup(null)),
            for (final g in groups)
              _chip(g, selected == g, () => media.setSelectedGroup(g)),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, bool active, VoidCallback onTap) {
    return XTextButton(
      text: label,
      size: XTextButtonSize.flexible,
      type: active ? XTextButtonType.primary : XTextButtonType.defaultType,
      onPressed: onTap,
    );
  }
}

/// 显示大小弹窗(右上角大小图标打开)。
class ChannelSizeDialog extends StatelessWidget {
  const ChannelSizeDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final media = Provider.of<MediaProvider>(context);
    final level = media.gridSizeLevel; // 0 最大 .. 4 最小

    return XDialogShell(
      title: l.itemSize,
      child: Row(
        children: [
          Text(l.itemSize,
              style: const TextStyle(color: AppTokens.textSecondary)),
          const Spacer(),
          XIconButton(
            icon: Icons.zoom_out, // 更小(列更多)
            onPressed:
                level >= 4 ? null : () => media.setGridSizeLevel(level + 1),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.s8),
            child: Text('${5 - level} / 5',
                style: const TextStyle(color: AppTokens.textPrimary)),
          ),
          XIconButton(
            icon: Icons.zoom_in, // 更大(列更少)
            onPressed:
                level <= 0 ? null : () => media.setGridSizeLevel(level - 1),
          ),
        ],
      ),
    );
  }
}

/// 「启动时自动更新」弹窗:分别开关 刷新频道 / 刷新节目单。沿用统一弹窗外壳与设计 token。
class AutoRefreshDialog extends StatelessWidget {
  const AutoRefreshDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final store = context.watch<ProMembership>();
    final unlocked = store.canUseLanPro;
    return XDialogShell(
      title: l.autoRefreshOnLaunch,
      child: Consumer<MediaProvider>(
        builder: (context, mp, _) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _row(
              context: context,
              label: l.refreshChannels,
              value: unlocked && mp.autoRefreshChannels,
              unlocked: unlocked,
              onChanged: (v) async {
                if (v && !unlocked) {
                  if (!await ensureLanProAccess(context)) return;
                }
                await mp.setAutoRefreshChannels(v);
              },
            ),
            const SizedBox(height: AppDimens.s8),
            _row(
              context: context,
              label: l.refreshProgrammes,
              value: unlocked && mp.autoRefreshProgrammes,
              unlocked: unlocked,
              onChanged: (v) async {
                if (v && !unlocked) {
                  if (!await ensureLanProAccess(context)) return;
                }
                await mp.setAutoRefreshProgrammes(v);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _row({
    required BuildContext context,
    required String label,
    required bool value,
    required bool unlocked,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(color: AppTokens.textPrimary),
                ),
              ),
              if (!unlocked) ...[
                const SizedBox(width: 8),
                buildProPill(),
              ],
            ],
          ),
        ),
        Switch(
          value: value,
          activeThumbColor: AppTokens.brand,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
