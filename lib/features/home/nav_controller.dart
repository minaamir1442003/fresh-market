import 'package:flutter/material.dart';

/// Bottom-navigation index shared between the shell and any page that wants
/// to jump to another tab (e.g. "Track order" -> Orders tab).
///
/// بيحتفظ كمان بـ history للتابات اللي المستخدم زارها، عشان زرار الرجوع
/// يرجّعه للتاب اللي قبله بدل ما يقفل الـ app.
class NavController extends ChangeNotifier {
  int index = 0;
  final List<int> _history = [];

  /// فيه تاب نرجعله؟
  bool get canGoBack => _history.isNotEmpty;

  void go(int i) {
    if (index == i) return;
    if (i == 0) {
      // الرئيسية هي الجذر: نصفّر الـ history.
      _history.clear();
    } else {
      _history.remove(i); // ما نكررش نفس التاب في الـ history
      _history.add(index);
    }
    index = i;
    notifyListeners();
  }

  /// يرجع للتاب اللي قبله. بترجع true لو رجع فعلاً.
  bool back() {
    if (_history.isEmpty) return false;
    index = _history.removeLast();
    notifyListeners();
    return true;
  }
}
