import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:xplayer/presentation/screens/home.dart';
import 'package:xplayer/providers/media_provider.dart';
import 'package:xplayer/localization/app_localizations.dart';
import 'package:xplayer_storekit/xplayer_storekit.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // 放到首帧之后再初始化:initializeApp 起步就会 notifyListeners,
    // 若在 initState 同步触发会报 "setState() called during build"。
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _initializeAndNavigate());
  }

  void _initializeAndNavigate() async {
    final mediaProvider = Provider.of<MediaProvider>(context, listen: false);
    final pro = Provider.of<ProMembership>(context, listen: false);

    if (!pro.ready) {
      await pro.refresh().timeout(
        const Duration(milliseconds: 1200),
        onTimeout: () {},
      );
    }

    // 初始化应用数据（启动时自动更新仅对已解锁或社区包生效）
    await mediaProvider.initializeApp(allowAutoRefresh: pro.canUseLanPro);

    // 确保至少显示启动屏1秒
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 18, 18, 18),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Image(
              width: 300,
              image: AssetImage('assets/images/mini-logo.png'),
            ),
            const SizedBox(height: 20),
            Text(
              localizations.appDescription,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 40),
            Consumer<MediaProvider>(
              builder: (context, mediaProvider, child) {
                return mediaProvider.isInitializing
                    ? Column(
                        children: [
                          const CircularProgressIndicator(
                            color: Colors.green,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            localizations.loading,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }
}
