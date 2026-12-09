import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper around SharedPreferences.
/// Keys are scoped per user (`u_<uid>_<key>`) unless [global] is true,
/// so every account keeps its own cart / orders / favourites on the device.
class StorageService {
  StorageService(this._p);
  final SharedPreferences _p;

  /// Set by the session when the user logs in / out.
  String uid = 'guest';

  String _k(String key, bool global) => global ? 'g_$key' : 'u_${uid}_$key';

  String? getString(String key, {bool global = false}) => _p.getString(_k(key, global));
  Future<void> setString(String key, String v, {bool global = false}) =>
      _p.setString(_k(key, global), v);

  bool getBool(String key, {bool def = false, bool global = false}) =>
      _p.getBool(_k(key, global)) ?? def;
  Future<void> setBool(String key, bool v, {bool global = false}) =>
      _p.setBool(_k(key, global), v);

  Future<void> remove(String key, {bool global = false}) => _p.remove(_k(key, global));

  Future<void> writeJson(String key, Object value, {bool global = false}) =>
      _p.setString(_k(key, global), jsonEncode(value));

  List<Map<String, dynamic>> readList(String key, {bool global = false}) {
    final s = _p.getString(_k(key, global));
    if (s == null) return [];
    try {
      return (jsonDecode(s) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Map<String, dynamic>? readMap(String key, {bool global = false}) {
    final s = _p.getString(_k(key, global));
    if (s == null) return null;
    try {
      return Map<String, dynamic>.from(jsonDecode(s) as Map);
    } catch (_) {
      return null;
    }
  }

  List<String> readStrings(String key, {bool global = false}) =>
      _p.getStringList(_k(key, global)) ?? [];
  Future<void> writeStrings(String key, List<String> v, {bool global = false}) =>
      _p.setStringList(_k(key, global), v);
}
