import 'package:flutter/material.dart';
import 'package:pixiv_shaft/src/settings/app_settings.dart';
import 'package:pixiv_shaft/src/ui/settings/settings_widgets.dart';

class AppearanceSettingsPage extends StatelessWidget {
  const AppearanceSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('外观')),
      body: AnimatedBuilder(
        animation: settings,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SettingsSection(
              title: '主题模式',
              children: [
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(value: ThemeMode.system, label: Text('跟随系统')),
                    ButtonSegment(value: ThemeMode.light, label: Text('浅色')),
                    ButtonSegment(value: ThemeMode.dark, label: Text('深色')),
                  ],
                  selected: {settings.themeMode},
                  onSelectionChanged: (value) => settings.setThemeMode(value.first),
                ),
              ],
            ),
            SettingsSection(
              title: '主题色',
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (var i = 0; i < themeSeedColors.length; i++)
                      SettingsColorDot(
                        color: themeSeedColors[i],
                        selected: settings.themeColorIndex == i,
                        onTap: () => settings.setThemeColorIndex(i),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
