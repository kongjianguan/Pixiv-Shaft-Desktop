import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:pixiv_shaft/src/settings/app_settings.dart';
import 'package:pixiv_shaft/src/ui/settings/settings_widgets.dart';

class DownloadSettingsPage extends StatefulWidget {
  const DownloadSettingsPage({super.key});

  @override
  State<DownloadSettingsPage> createState() => _DownloadSettingsPageState();
}

class _DownloadSettingsPageState extends State<DownloadSettingsPage> {
  final AppSettings _settings = AppSettings.instance;
  late final TextEditingController _rootPath;
  late final TextEditingController _illustTemplate;
  late final TextEditingController _ugoiraTemplate;
  late final TextEditingController _novelTemplate;

  @override
  void initState() {
    super.initState();
    _rootPath = TextEditingController(text: _settings.downloadRootPath);
    _illustTemplate = TextEditingController(text: _settings.illustFileNameTemplate);
    _ugoiraTemplate = TextEditingController(text: _settings.ugoiraFileNameTemplate);
    _novelTemplate = TextEditingController(text: _settings.novelFileNameTemplate);
  }

  @override
  void dispose() {
    _rootPath.dispose();
    _illustTemplate.dispose();
    _ugoiraTemplate.dispose();
    _novelTemplate.dispose();
    super.dispose();
  }

  Future<void> _chooseDownloadDirectory() async {
    final chosen = await getDirectoryPath(
      initialDirectory:
          _settings.downloadRootPath.isEmpty ? null : _settings.downloadRootPath,
      confirmButtonText: '选择',
    );
    if (chosen != null && chosen.isNotEmpty) {
      _rootPath.text = chosen;
      await _settings.setDownloadRootPath(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('下载')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SettingsSection(
            title: '下载目录',
            children: [
              const Text('所有下载文件保存在该目录下，模板中的路径相对此目录。'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _rootPath,
                      decoration: const InputDecoration(
                        labelText: '下载目录',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: _settings.setDownloadRootPath,
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: _chooseDownloadDirectory,
                    child: const Text('选择…'),
                  ),
                ],
              ),
            ],
          ),
          SettingsSection(
            title: '文件名模板',
            children: [
              const Text('花括号内为占位变量，可包含子目录。'),
              const SizedBox(height: 8),
              SettingsTemplateRow(
                title: '插画文件名模板',
                description: '每张插画图片的命名方式',
                controller: _illustTemplate,
                onChanged: _settings.setIllustFileNameTemplate,
              ),
              SettingsTemplateRow(
                title: '动图文件名模板',
                description: '动图转换为 GIF 后的命名方式',
                controller: _ugoiraTemplate,
                onChanged: _settings.setUgoiraFileNameTemplate,
              ),
              SettingsTemplateRow(
                title: '小说文件名模板',
                description: '小说导出的命名方式',
                controller: _novelTemplate,
                onChanged: _settings.setNovelFileNameTemplate,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
