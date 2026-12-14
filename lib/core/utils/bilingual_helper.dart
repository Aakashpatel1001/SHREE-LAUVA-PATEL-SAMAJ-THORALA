import 'package:intl/intl.dart';

/// Helpers for Gujarati-first bilingual Firestore data and Indian formatting.
class BilingualHelper {
  BilingualHelper._();

  /// Returns English text when English is selected and non-empty;
  /// otherwise falls back to Gujarati (the primary community language).
  static String pick({
    required String gu,
    required String en,
    required bool isEnglish,
  }) {
    final cleanGu = gu.trim();
    final cleanEn = en.trim();
    if (isEnglish && cleanEn.isNotEmpty) {
      return cleanEn;
    }
    return cleanGu.isNotEmpty ? cleanGu : cleanEn;
  }

  /// Formats an amount in Indian Rupee format (e.g., ₹1,25,000).
  static String formatRupees(num amount) {
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  /// Formats a DateTime cleanly in Gujarati or English.
  static String formatDate(DateTime? date, {required bool isEnglish}) {
    if (date == null) return '';
    final locale = isEnglish ? 'en_IN' : 'gu_IN';
    return DateFormat.yMMMd(locale).format(date);
  }
}
