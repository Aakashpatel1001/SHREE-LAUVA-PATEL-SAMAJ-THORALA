import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores and persists the user's selected app language (Gujarati by default).
class LocaleProvider extends ChangeNotifier {
  static const String _prefKey = 'samaj_language_code';

  Locale _locale = const Locale('gu');

  Locale get locale => _locale;
  bool get isEnglish => _locale.languageCode == 'en';
  bool get isGujarati => _locale.languageCode == 'gu';

  /// Loads previously saved language from SharedPreferences on app startup.
  Future<void> loadSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString(_prefKey);
    if (savedCode == 'en' || savedCode == 'gu') {
      _locale = Locale(savedCode!);
      notifyListeners();
    }
  }

  /// Changes the app language and saves the choice locally.
  Future<void> setLanguage(String languageCode) async {
    if (languageCode != 'gu' && languageCode != 'en') return;
    if (_locale.languageCode == languageCode) return;

    _locale = Locale(languageCode);
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, languageCode);
  }

  /// Toggles between Gujarati and English.
  Future<void> toggleLanguage() async {
    await setLanguage(isEnglish ? 'gu' : 'en');
  }
}
