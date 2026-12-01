import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pixiv_shaft/src/rust/api/illust.dart';
import 'package:pixiv_shaft/src/rust/api/store.dart';
import 'package:pixiv_shaft/src/rust/frb_generated.dart';
import 'package:pixiv_shaft/src/settings/app_settings.dart';
import 'package:pixiv_shaft/src/ui/settings/network_settings_page.dart';
import 'package:pixiv_shaft/src/ui/settings_page.dart';
import 'package:pixiv_shaft/src/ui/widgets/paged_grid.dart';

IllustSummary _illust(int id, int aiType) => IllustSummary(
      id: id,
      title: '作品' + id.toString(),
      xRestrict: 0,
      aiType: aiType,
      authorId: 1,
      authorName: '作者',
      pageCount: 1,
      width: 100,
      height: 100,
      totalBookmarks: 0,
      imageUrl: 'https://example.com/' + id.toString() + '.png',
    );

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await RustLib.init();
    await AppSettings.instance.load();
  });

  testWidgets('设置入口列出八个分类并能进入网络详情页', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppSettings.instance.theme(Brightness.light),
      home: const SettingsPage(),
    ));
    await tester.pumpAndSettle();

    for (final title in ['外观', '作品流', '小说流', '历史记录', '下载', '内容流', '网络', '账号']) {
      expect(find.text(title), findsOneWidget);
    }

    await tester.tap(find.text('网络'));
    await tester.pumpAndSettle();
    expect(find.text('SNI Bypass'), findsOneWidget);
    expect(find.text('代理'), findsOneWidget);
  });

  testWidgets('网络两个开关写入并持久化设置', (tester) async {
    final settings = AppSettings.instance;
    await settings.setDirectConnect(true);
    await settings.setUseProxy(false);

    await tester.pumpWidget(const MaterialApp(home: NetworkSettingsPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('代理'));
    await tester.pumpAndSettle();
    expect(settings.useProxy, isTrue);
    expect(await setting(key: 'useProxy'), 'true');

    await tester.tap(find.text('SNI Bypass'));
    await tester.pumpAndSettle();
    expect(settings.directConnect, isFalse);
    expect(await setting(key: 'isDirectConnect'), 'false');

    await settings.setUseProxy(false);
    await settings.setDirectConnect(true);
  });

  testWidgets('内容流开关写入设置', (tester) async {
    final settings = AppSettings.instance;
    await settings.setShowR18(false);
    await settings.setBlockAi(false);

    await tester.pumpWidget(MaterialApp(
      theme: settings.theme(Brightness.light),
      home: const SettingsPage(),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('内容流'));
    await tester.pumpAndSettle();
    expect(find.text('显示 R18 内容'), findsOneWidget);

    await tester.tap(find.text('屏蔽 AI 作品'));
    await tester.pumpAndSettle();
    expect(settings.blockAi, isTrue);
    expect(await setting(key: 'blockAi'), 'true');

    await settings.setBlockAi(false);
  });

  testWidgets('屏蔽 AI 让作品流隐藏 AI 作品', (tester) async {
    final settings = AppSettings.instance;
    await settings.setBlockAi(false);

    final items = [_illust(1, 0), _illust(2, 2), _illust(3, 0)];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: PagedGrid<IllustSummary>(
          loadFirst: () async => (items: items, nextUrl: ''),
          loadNext: (_) async => (items: <IllustSummary>[], nextUrl: ''),
          masonry: true,
          itemBuilder: (context, item, index) =>
              Text('id=' + item.id.toString()),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('id=1'), findsOneWidget);
    expect(find.text('id=2'), findsOneWidget);
    expect(find.text('id=3'), findsOneWidget);

    await settings.setBlockAi(true);
    await tester.pumpAndSettle();
    expect(find.text('id=1'), findsOneWidget);
    expect(find.text('id=2'), findsNothing);
    expect(find.text('id=3'), findsOneWidget);

    await settings.setBlockAi(false);
  });
}
