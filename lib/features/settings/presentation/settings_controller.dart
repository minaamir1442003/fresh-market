import 'package:flutter/material.dart';

import '../../../core/services/storage_service.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this._s);
  final StorageService _s;

  String lang = 'ar';
  bool notifOrders = true;
  bool notifOffers = true;

  bool get isAr => lang == 'ar';
  Locale get locale => Locale(lang);

  void load() {
    lang = _s.getString('lang', global: true) ?? 'ar';
    notifOrders = _s.getBool('notif_orders', def: true, global: true);
    notifOffers = _s.getBool('notif_offers', def: true, global: true);
  }

  Future<void> setLang(String code) async {
    if (lang == code) return;
    lang = code;
    notifyListeners();
    await _s.setString('lang', code, global: true);
  }

  Future<void> toggleLang() => setLang(isAr ? 'en' : 'ar');

  Future<void> setNotifOrders(bool v) async {
    notifOrders = v;
    notifyListeners();
    await _s.setBool('notif_orders', v, global: true);
  }

  Future<void> setNotifOffers(bool v) async {
    notifOffers = v;
    notifyListeners();
    await _s.setBool('notif_offers', v, global: true);
  }
}
