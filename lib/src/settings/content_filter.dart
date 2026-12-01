import 'package:pixiv_shaft/src/rust/api/illust.dart';
import 'package:pixiv_shaft/src/rust/api/novel.dart';
import 'package:pixiv_shaft/src/settings/app_settings.dart';

const int _aiGeneratedType = 2;

bool _isBlockedAi(Object? item) {
  if (item is IllustSummary) return item.aiType == _aiGeneratedType;
  if (item is NovelSummary) return item.aiType == _aiGeneratedType;
  return false;
}

List<T> applyContentFilter<T>(List<T> items) {
  if (!AppSettings.instance.blockAi) return items;
  return items.where((item) => !_isBlockedAi(item)).toList();
}
