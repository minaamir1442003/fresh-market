import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';

/// Number / date formatting that follows the app language
/// (Arabic-Indic digits in Arabic, normal digits in English).
class Fmt {
  Fmt._();
  static const _arDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

  static String digits(String s, bool ar) {
    if (!ar) return s;
    final b = StringBuffer();
    for (final r in s.runes) {
      if (r >= 48 && r <= 57) {
        b.write(_arDigits[r - 48]);
      } else if (r == 46) {
        b.write('٫');
      } else {
        b.writeCharCode(r);
      }
    }
    return b.toString();
  }

  static String number(num v, bool ar) {
    final s = v.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
    return digits(s, ar);
  }

  static String money(num v, bool ar) {
    final n = number(v, ar);
    return ar ? '$n ج.م' : 'EGP $n';
  }

  static String time(DateTime d, bool ar) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    final suffix = d.hour >= 12 ? (ar ? 'م' : 'PM') : (ar ? 'ص' : 'AM');
    return digits('$h:$m', ar) + (ar ? ' $suffix' : ' $suffix');
  }

  static String date(DateTime d, String lang) {
    final ar = lang == 'ar';
    final month = AppStrings.get('month_${d.month}', lang);
    return digits('${d.day}', ar) + ' $month ' + digits('${d.year}', ar);
  }

  static String shortDate(DateTime d, String lang) {
    final ar = lang == 'ar';
    final month = AppStrings.get('month_${d.month}', lang);
    return digits('${d.day}', ar) + ' $month';
  }
}

extension AppContext on BuildContext {
  String get lang => Localizations.localeOf(this).languageCode;
  bool get isAr => lang == 'ar';
  String t(String key, [Map<String, String>? args]) => AppStrings.get(key, lang, args);

  /// Localised number.
  String nf(num v) => Fmt.number(v, isAr);
  String money(num v) => Fmt.money(v, isAr);
  String digits(String s) => Fmt.digits(s, isAr);
  String time(DateTime d) => Fmt.time(d, isAr);
  String date(DateTime d) => Fmt.date(d, lang);
  String shortDate(DateTime d) => Fmt.shortDate(d, lang);

  IconData get backIcon => isAr ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded;
  IconData get chevron => isAr ? Icons.chevron_left_rounded : Icons.chevron_right_rounded;

  double get screenW => MediaQuery.sizeOf(this).width;
  double get screenH => MediaQuery.sizeOf(this).height;
  bool get isTablet => screenW >= 700;
  bool get isWide => screenW >= 1000;
}

/// Arabic-friendly text normalisation for search.
String normalizeSearch(String s) {
  var r = s.trim().toLowerCase();
  r = r
      .replaceAll(RegExp(r'[ً-ْـ]'), '')
      .replaceAll(RegExp('[إأآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي');
  return r;
}
