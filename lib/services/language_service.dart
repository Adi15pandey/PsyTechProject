import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_language.dart';

class LanguageService {
  static const String _languageKey = 'app_language';

  Future<void> setLanguage(AppLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, language.code);
  }

  Future<AppLanguage> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString(_languageKey);
    if (languageCode == 'hi') {
      return AppLanguage.hindi;
    }
    return AppLanguage.english; // Default to English
  }

  Future<bool> isHindi() async {
    final language = await getLanguage();
    return language == AppLanguage.hindi;
  }
}
