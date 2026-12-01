import 'package:flutter/material.dart';
import 'package:pixiv_shaft/src/settings/app_settings.dart';
import 'package:pixiv_shaft/src/ui/settings/settings_widgets.dart';

class ContentSettingsPage extends StatelessWidget {
  const ContentSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('内容流')),
      body: AnimatedBuilder(
        animation: settings,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SettingsSection(
              title: '内容可见性',
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('显示 R18 内容'),
                  subtitle: const Text('关闭后各列表与排行隐藏 R18 作品'),
                  value: settings.showR18,
                  onChanged: settings.setShowR18,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('屏蔽 AI 作品'),
                  subtitle: const Text('开启后各列表隐藏 AI 生成的作品'),
                  value: settings.blockAi,
                  onChanged: settings.setBlockAi,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
