import 'package:flutter/material.dart';
import 'package:pixiv_shaft/src/settings/app_settings.dart';
import 'package:pixiv_shaft/src/ui/settings/account_settings_page.dart';
import 'package:pixiv_shaft/src/ui/settings/appearance_settings_page.dart';
import 'package:pixiv_shaft/src/ui/settings/content_settings_page.dart';
import 'package:pixiv_shaft/src/ui/settings/download_settings_page.dart';
import 'package:pixiv_shaft/src/ui/settings/history_settings_page.dart';
import 'package:pixiv_shaft/src/ui/settings/network_settings_page.dart';
import 'package:pixiv_shaft/src/ui/settings/novel_feed_settings_page.dart';
import 'package:pixiv_shaft/src/ui/settings/work_feed_settings_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: AnimatedBuilder(
        animation: settings,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  _entry(
                    context,
                    icon: Icons.palette_outlined,
                    title: '外观',
                    subtitle: '主题模式：' + _modeLabel(settings.themeMode),
                    page: const AppearanceSettingsPage(),
                  ),
                  _divider(),
                  _entry(
                    context,
                    icon: Icons.grid_view_outlined,
                    title: '作品流',
                    subtitle:
                        '宽度 ' +
                        settings.workMaxColumnWidth.round().toString() +
                        'dp，最多 ' +
                        settings.workMaxColumns.toString() +
                        ' 列，标题 ' +
                        settings.workTitleMaxLines.toString() +
                        ' 行',
                    page: const WorkFeedSettingsPage(),
                  ),
                  _divider(),
                  _entry(
                    context,
                    icon: Icons.menu_book_outlined,
                    title: '小说流',
                    subtitle:
                        '宽度 ' +
                        settings.novelMaxColumnWidth.round().toString() +
                        'dp，最多 ' +
                        settings.novelMaxColumns.toString() +
                        ' 列，标题 ' +
                        settings.novelTitleMaxLines.toString() +
                        ' 行',
                    page: const NovelFeedSettingsPage(),
                  ),
                  _divider(),
                  _entry(
                    context,
                    icon: Icons.history_outlined,
                    title: '历史记录',
                    subtitle: settings.saveBrowseHistory ? '记录浏览历史' : '不记录浏览历史',
                    page: const HistorySettingsPage(),
                  ),
                  _divider(),
                  _entry(
                    context,
                    icon: Icons.download_outlined,
                    title: '下载',
                    subtitle: settings.downloadRootPath.isEmpty
                        ? '未设置下载目录'
                        : settings.downloadRootPath,
                    page: const DownloadSettingsPage(),
                  ),
                  _divider(),
                  _entry(
                    context,
                    icon: Icons.filter_alt_outlined,
                    title: '内容流',
                    subtitle:
                        'R18 ' +
                        (settings.showR18 ? '显示' : '隐藏') +
                        '，AI 作品' +
                        (settings.blockAi ? '屏蔽' : '显示'),
                    page: const ContentSettingsPage(),
                  ),
                  _divider(),
                  _entry(
                    context,
                    icon: Icons.wifi_outlined,
                    title: '网络',
                    subtitle:
                        'SNI Bypass ' +
                        (settings.directConnect ? '开' : '关') +
                        '，代理 ' +
                        (settings.useProxy ? '开' : '关'),
                    page: const NetworkSettingsPage(),
                  ),
                  _divider(),
                  _entry(
                    context,
                    icon: Icons.person_outline,
                    title: '账号',
                    subtitle: '登录状态与退出登录',
                    page: const AccountSettingsPage(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _entry(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget page,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => page),
      ),
    );
  }

  Widget _divider() => const Divider(height: 1, indent: 56);

  String _modeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return '浅色';
      case ThemeMode.dark:
        return '深色';
      case ThemeMode.system:
        return '跟随系统';
    }
  }
}
