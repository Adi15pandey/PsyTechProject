import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class StorageService {
  static const String _userKey = 'user_data';
  static const String _downloadedQuotesKey = 'downloaded_quotes';

  // User Data
  Future<void> saveUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<UserModel?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(_userKey);
    if (userData != null) {
      return UserModel.fromJson(jsonDecode(userData));
    }
    return null;
  }

  Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  // Downloaded Quotes
  Future<void> saveDownloadedQuote(String quotePath) async {
    final prefs = await SharedPreferences.getInstance();
    final quotes = await getDownloadedQuotes();
    quotes.add(quotePath);
    await prefs.setStringList(_downloadedQuotesKey, quotes);
  }

  Future<List<String>> getDownloadedQuotes() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_downloadedQuotesKey) ?? [];
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final user = await getUser();
    return user != null && user.phoneNumber.isNotEmpty;
  }
}
