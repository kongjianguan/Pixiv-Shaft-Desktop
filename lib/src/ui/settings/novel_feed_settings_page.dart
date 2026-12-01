import 'package:flutter/material.dart';
import 'package:pixiv_shaft/src/settings/app_settings.dart';
import 'package:pixiv_shaft/src/ui/settings/settings_widgets.dart';

class NovelFeedSettingsPage extends StatelessWidget {
  const NovelFeedSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('小说流')),
      body: AnimatedBuilder(
        animation: settings,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SettingsSection(
              title: '布局',
              children: [
                SettingsSliderRow(
                  label: '单列最大宽度',
                  value: settings.novelMaxColumnWidth,
                  min: 260,
                  max: 720,
                  divisions: 23,
                  onChanged: (value) => settings.setNovelLayout(maxColumnWidth: value),
                ),
                SettingsSliderRow(
                  label: '最大列数',
                  value: settings.novelMaxColumns.toDouble(),
                  min: 1,
                  max: 8,
                  divisions: 7,
                  onChanged: (value) =>
                      settings.setNovelLayout(maxColumns: value.round()),
                ),
                SettingsSliderRow(
                  label: '标题行数',
                  value: settings.novelTitleMaxLines.toDouble(),
                  min: 1,
                  max: 5,
                  divisions: 4,
                  onChanged: (value) =>
                      settings.setNovelLayout(titleMaxLines: value.round()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
