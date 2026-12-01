import 'package:flutter/material.dart';
import 'package:pixiv_shaft/src/settings/app_settings.dart';
import 'package:pixiv_shaft/src/ui/settings/settings_widgets.dart';

class NetworkSettingsPage extends StatelessWidget {
  const NetworkSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('网络')),
      body: AnimatedBuilder(
        animation: settings,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SettingsSection(
              title: '连接方式',
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('SNI Bypass'),
                  subtitle: const Text(
                    '开启后接口走加密 SNI 与 QUIC，图片请求不发送 SNI；关闭后走普通 HTTPS',
                  ),
                  value: settings.directConnect,
                  onChanged: settings.setDirectConnect,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('代理'),
                  subtitle: const Text(
                    '关闭时跳过全部系统与环境代理；开启时使用系统代理',
                  ),
                  value: settings.useProxy,
                  onChanged: settings.setUseProxy,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
