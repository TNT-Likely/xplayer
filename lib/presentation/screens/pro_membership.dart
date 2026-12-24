import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:xplayer/localization/app_localizations.dart';
import 'package:xplayer/presentation/screens/guide_studio.dart';
import 'package:xplayer/presentation/screens/icloud_sync_screen.dart';
import 'package:xplayer/presentation/screens/lan_sync_screen.dart';
import 'package:xplayer/presentation/screens/remote_input.dart';
import 'package:xplayer/shared/theme/app_tokens.dart';
import 'package:xplayer_storekit/xplayer_storekit.dart';

ThemeData guideTheme() => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppTokens.brand,
    brightness: Brightness.dark,
  ),
  scaffoldBackgroundColor: const Color(0xff101413),
  useMaterial3: true,
);

/// Small pill tag used on gated actions before Pro is unlocked.
Widget buildProPill({String label = 'PRO', bool onFilled = false}) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
  decoration: BoxDecoration(
    color: onFilled
        ? Colors.black.withValues(alpha: 0.14)
        : AppTokens.brand.withValues(alpha: 0.18),
    borderRadius: BorderRadius.circular(6),
    border: Border.all(
      color: onFilled
          ? const Color(0xff003824).withValues(alpha: 0.45)
          : AppTokens.brand.withValues(alpha: 0.65),
      width: 0.9,
    ),
  ),
  child: Text(
    label,
    style: TextStyle(
      color: onFilled ? const Color(0xff003824) : AppTokens.brand,
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
    ),
  ),
);

/// Ensures full Pro access (cloud config snapshots & selective restore, programme keyword tracking).
Future<bool> ensureProAccess(BuildContext context) async {
  final store = context.read<ProMembership>();
  if (store.canUsePro) return true;
  await Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => const ProMembershipScreen(popOnUnlock: true),
    ),
  );
  return store.canUsePro;
}

/// Ensures LAN/Cast Pro access (LAN config sync apply, phone-to-TV remote URL push, DLNA cast).
/// Pre-2.8.0 Production App Store users retain legacy LAN access automatically.
Future<bool> ensureLanProAccess(BuildContext context) async {
  final store = context.read<ProMembership>();
  if (store.canUseLanPro) return true;
  await Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => const ProMembershipScreen(popOnUnlock: true),
    ),
  );
  return store.canUseLanPro;
}

class ProMembershipScreen extends StatefulWidget {
  const ProMembershipScreen({super.key, this.popOnUnlock = false});

  final bool popOnUnlock;

  @override
  State<ProMembershipScreen> createState() => _ProMembershipScreenState();
}

class _ProMembershipScreenState extends State<ProMembershipScreen> {
  ProPlan _selected = ProPlan.lifetime;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final store = context.read<ProMembership>();
    await Future.wait([store.refresh(), store.loadPrices()]);
    if (mounted) setState(() => _loading = false);
  }

  String _name(ProPlan plan, AppLocalizations l) => switch (plan) {
    ProPlan.lifetime => l.proLifetime,
    ProPlan.yearly => l.proYearly,
    ProPlan.monthly => l.proMonthly,
  };

  String _period(ProPlan plan, AppLocalizations l) => switch (plan) {
    ProPlan.lifetime => l.proOneTime,
    ProPlan.yearly => l.proAnnualRenew,
    ProPlan.monthly => l.proMonthlyRenew,
  };

  void _handleStatus(String status, ProMembership store) {
    if (!mounted || status == 'cancelled') return;
    final l = AppLocalizations.of(context)!;
    final message = switch (status) {
      'purchased' => l.proPurchased,
      'restored' => l.proRestored,
      'nothing' => l.proRestoreNone,
      'pending' => l.proPending,
      _ => l.proStoreError,
    };
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    if (widget.popOnUnlock &&
        (status == 'purchased' || status == 'restored') &&
        store.canUsePro &&
        Navigator.of(context).canPop()) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _purchase(ProMembership store) async {
    final l = AppLocalizations.of(context)!;
    final plan = _selected;
    if (plan == ProPlan.lifetime && store.subscribed) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.proLifetime),
          content: Text(l.proCancelNotice),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.proBack),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.proContinue),
            ),
          ],
        ),
      );
      if (proceed != true || !mounted) return;
    }
    final status = await store.buy(plan);
    _handleStatus(status, store);
  }

  Future<void> _link(String url) async {
    try {
      if (!await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      )) {
        if (mounted) _handleStatus('error', context.read<ProMembership>());
      }
    } catch (_) {
      if (mounted) _handleStatus('error', context.read<ProMembership>());
    }
  }

  Widget _benefitRow(IconData icon, String title, String detail) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2, right: 12),
            child: Icon(icon, color: AppTokens.brand, size: 21),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 1.5),
                Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.32,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final store = context.watch<ProMembership>();
    final price = store.prices[_selected.productId];
    final enabled =
        store.ready &&
        !store.stateFailed &&
        !store.busy &&
        price != null &&
        !store.active.contains(_selected.productId);
    final zh = Localizations.localeOf(context).languageCode == 'zh';
    final activeNames = ProPlan.values
        .where((p) => store.active.contains(p.productId))
        .map((p) => _name(p, l))
        .join(' / ');

    return Theme(
      data: guideTheme(),
      child: Scaffold(
        appBar: AppBar(title: const Text('XPlayer Pro')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 550),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.proLead,
                    style: const TextStyle(
                      fontSize: 26,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.proDescription,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _benefitRow(
                    Icons.cloud_sync_outlined,
                    l.proBenefitSnapshotTitle,
                    l.proBenefitSnapshotDetail,
                  ),
                  _benefitRow(
                    Icons.devices_outlined,
                    l.proBenefitLanTitle,
                    l.proBenefitLanDetail,
                  ),
                  _benefitRow(
                    Icons.phonelink_outlined,
                    l.proBenefitRemoteTitle,
                    l.proBenefitRemoteDetail,
                  ),
                  _benefitRow(
                    Icons.cast_connected_outlined,
                    l.proBenefitCastTitle,
                    l.proBenefitCastDetail,
                  ),
                  _benefitRow(
                    Icons.bookmark_added_outlined,
                    l.proBenefitTrackerTitle,
                    l.proBenefitTrackerDetail,
                  ),
                  if (store.legacyLan && !store.canUsePro) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xff193b2e),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        l.proLegacyNotice,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.35,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                  const Divider(height: 22),
                  if (store.canUsePro) ...[
                    Text(
                      activeNames.isEmpty
                          ? l.proMember
                          : '${l.proMember} · $activeNames',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (isAppleSyncPlatform)
                          OutlinedButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const IcloudSyncScreen(),
                              ),
                            ),
                            icon: const Icon(
                              Icons.cloud_sync_outlined,
                              size: 18,
                            ),
                            label: Text(l.icloudSync),
                          ),
                        OutlinedButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LanSyncScreen(),
                            ),
                          ),
                          icon: const Icon(Icons.devices_outlined, size: 18),
                          label: Text(l.lanSync),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RemoteInputScreen(),
                            ),
                          ),
                          icon: const Icon(Icons.phonelink_outlined, size: 18),
                          label: Text(l.remoteInput),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const GuideStudioScreen(),
                            ),
                          ),
                          icon: const Icon(Icons.live_tv, size: 18),
                          label: Text(l.proOpenStudio),
                        ),
                      ],
                    ),
                    if (store.subscribed) ...[
                      if (store.lifetime) ...[
                        const SizedBox(height: 8),
                        Text(l.proCancelNotice),
                      ],
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: () => _link(
                            'https://apps.apple.com/account/subscriptions',
                          ),
                          child: Text(l.proManage),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                  ],
                  if (store.ready && !store.supported)
                    Text(l.proUnsupported)
                  else if (!store.lifetime) ...[
                    Text(
                      l.proPlans,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final plan in ProPlan.values)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Builder(
                          builder: (context) {
                            final selected = plan == _selected;
                            return Semantics(
                              selected: selected,
                              button: true,
                              child: Material(
                                color: selected
                                    ? const Color(0xff193b2e)
                                    : const Color(0xff1d2321),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: selected
                                        ? AppTokens.brand
                                        : Colors.transparent,
                                    width: 1.4,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: ListTile(
                                  dense: true,
                                  visualDensity: const VisualDensity(
                                    vertical: -0.5,
                                  ),
                                  onTap: store.busy
                                      ? null
                                      : () => setState(() => _selected = plan),
                                  leading: Icon(
                                    selected
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_off,
                                    color: selected
                                        ? AppTokens.brand
                                        : Colors.white54,
                                  ),
                                  title: Text(
                                    _name(plan, l),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(_period(plan, l)),
                                  trailing: Text(
                                    store.prices[plan.productId] ?? '—',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 2),
                    FilledButton(
                      onPressed: enabled ? () => _purchase(store) : null,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        child: Text(
                          [
                            if (store.active.contains(_selected.productId))
                              l.proActive
                            else if (_selected == ProPlan.lifetime)
                              l.proLifetimeBuy
                            else
                              l.proSubscribe,
                            if (price != null) price,
                          ].join(' · '),
                        ),
                      ),
                    ),
                  ],
                  if (_loading || store.busy) ...[
                    const SizedBox(height: 8),
                    const LinearProgressIndicator(),
                  ] else if (store.supported &&
                      (store.stateFailed ||
                          (!store.lifetime &&
                              store.prices.length !=
                                  ProPlan.values.length))) ...[
                    const SizedBox(height: 8),
                    Text(
                      store.stateFailed ? l.proStateError : l.proUnavailable,
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() => _loading = true);
                        unawaited(_load());
                      },
                      child: Text(l.proRetry),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Text(
                    l.proSubscriptionNote,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton(
                        onPressed: store.busy || !store.supported
                            ? null
                            : () async => _handleStatus(
                                await store.restore(),
                                store,
                              ),
                        child: Text(l.proRestore),
                      ),
                      TextButton(
                        onPressed: () => _link(
                          'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/',
                        ),
                        child: Text(l.proTerms),
                      ),
                      TextButton(
                        onPressed: () => _link(
                          'https://xplayer.beejz.com/${zh ? 'zh/' : ''}privacy',
                        ),
                        child: Text(l.proPrivacy),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
