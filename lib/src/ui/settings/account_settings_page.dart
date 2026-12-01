import 'package:flutter/material.dart';
import 'package:pixiv_shaft/src/rust/api/auth.dart';
import 'package:pixiv_shaft/src/ui/login_screen.dart';
import 'package:pixiv_shaft/src/ui/settings/settings_widgets.dart';

class AccountSettingsPage extends StatelessWidget {
  const AccountSettingsPage({super.key});

  Future<void> _logout(BuildContext context) async {
    await logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('账号')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SettingsSection(
            title: '登录状态',
            children: [
              const Text('退出后需要重新通过 Pixiv 授权登录。'),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  onPressed: () => _logout(context),
                  child: const Text('退出登录'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
