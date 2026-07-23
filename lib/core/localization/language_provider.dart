import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_strings.dart';

class LanguageNotifier extends StateNotifier<AppLanguage> {
  static const String _prefKey = 'rhythm_sheet_app_language';

  LanguageNotifier() : super(AppLanguage.english) {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final String? langStr = prefs.getString(_prefKey);
    if (langStr == 'marathi') {
      state = AppLanguage.marathi;
    } else {
      state = AppLanguage.english;
    }
  }

  Future<void> toggleLanguage() async {
    final newLang = state == AppLanguage.english ? AppLanguage.marathi : AppLanguage.english;
    state = newLang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, newLang == AppLanguage.marathi ? 'marathi' : 'english');
  }

  Future<void> setLanguage(AppLanguage lang) async {
    state = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, lang == AppLanguage.marathi ? 'marathi' : 'english');
  }
}

final languageProvider = StateNotifierProvider<LanguageNotifier, AppLanguage>((ref) {
  return LanguageNotifier();
});
