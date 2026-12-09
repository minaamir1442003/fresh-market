import 'strings_common.dart';
import 'strings_screens.dart';
import 'strings_misc.dart';
import 'strings_rewards.dart';

/// Tiny translation layer (Arabic / English) — no code generation needed.
/// Each entry is  'key': ('arabic', 'english').
/// Placeholders look like {n}, {a}, {id} and are filled by [get].
class AppStrings {
  AppStrings._();

  static final Map<String, (String, String)> _all = {
    ...stringsCommon,
    ...stringsScreens,
    ...stringsMisc,
    ...stringsRewards,
  };

  static String get(String key, String lang, [Map<String, String>? args]) {
    final e = _all[key];
    var s = e == null ? key : (lang == 'ar' ? e.$1 : e.$2);
    if (args != null) {
      args.forEach((k, v) => s = s.replaceAll('{$k}', v));
    }
    return s;
  }

  static bool has(String key) => _all.containsKey(key);
  static Iterable<String> get keys => _all.keys;
}
