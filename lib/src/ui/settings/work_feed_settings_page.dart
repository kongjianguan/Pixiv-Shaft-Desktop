import 'package:flutter/material.dart';
import 'package:pixiv_shaft/src/settings/app_settings.dart';
import 'package:pixiv_shaft/src/ui/settings/settings_widgets.dart';

class WorkFeedSettingsPage extends StatelessWidget {
  const WorkFeedSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('作品流')),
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
                  value: settings.workMaxColumnWidth,
                  min: 220,
                  max: 720,
                  divisions: 20,
                  onChanged: (value) => settings.setWorkLayout(maxColumnWidth: value),
                ),
                SettingsSliderRow(
                  label: '最大列数',
                  value: settings.workMaxColumns.toDouble(),
                  min: 1,
                  max: 8,
                  divisions: 7,
                  onChanged: (value) =>
                      settings.setWorkLayout(maxColumns: value.round()),
                ),
                SettingsSliderRow(
                  label: '标题行数',
                  value: settings.workTitleMaxLines.toDouble(),
                  min: 1,
                  max: 5,
                  divisions: 4,
                  onChanged: (value) =>
                      settings.setWorkLayout(titleMaxLines: value.round()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
