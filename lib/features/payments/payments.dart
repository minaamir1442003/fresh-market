import 'package:flutter/material.dart';

import '../../core/services/storage_service.dart';

/// Saved payment methods (demo: only the last 4 digits are stored, never the full PAN).
class PaymentController extends ChangeNotifier {
  PaymentController(this._s);
  final StorageService _s;

  String selected = 'cash'; // cash | card | wallet
  String? cardLast4;
  String cardBrand = 'visa';
  String cardHolder = '';
  String? walletPhone;

  bool get hasCard => cardLast4 != null;
  bool get hasWallet => walletPhone != null;

  void load() {
    final m = _s.readMap('payments') ?? {};
    selected = m['selected'] as String? ?? 'cash';
    cardLast4 = m['last4'] as String?;
    cardBrand = m['brand'] as String? ?? 'visa';
    cardHolder = m['holder'] as String? ?? '';
    walletPhone = m['wallet'] as String?;
    if (selected == 'card' && !hasCard) selected = 'cash';
    if (selected == 'wallet' && !hasWallet) selected = 'cash';
    notifyListeners();
  }

  void _commit() {
    _s.writeJson('payments', {
      'selected': selected,
      'last4': cardLast4,
      'brand': cardBrand,
      'holder': cardHolder,
      'wallet': walletPhone,
    });
    notifyListeners();
  }

  void select(String id) {
    selected = id;
    _commit();
  }

  void saveCard({required String number, required String holder}) {
    final digits = number.replaceAll(RegExp(r'\D'), '');
    cardLast4 = digits.substring(digits.length - 4);
    cardBrand = digits.startsWith('5') || digits.startsWith('2') ? 'mastercard' : 'visa';
    cardHolder = holder;
    selected = 'card';
    _commit();
  }

  void removeCard() {
    cardLast4 = null;
    if (selected == 'card') selected = 'cash';
    _commit();
  }

  void saveWallet(String phone) {
    walletPhone = phone;
    selected = 'wallet';
    _commit();
  }

  void removeWallet() {
    walletPhone = null;
    if (selected == 'wallet') selected = 'cash';
    _commit();
  }
}
