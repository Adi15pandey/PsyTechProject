import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class StorageService {
  static const String _userKey = 'user_data';
  static String _getDownloadedQuotesKey(String phoneNumber) => 'downloaded_quotes_$phoneNumber';

  Future<void> saveUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    final oldUserData = prefs.getString(_userKey);
    UserModel? oldUser;
    
    if (oldUserData != null) {
      try {
        oldUser = UserModel.fromJson(jsonDecode(oldUserData));
      } catch (e) {
        oldUser = null;
      }
    }

    if (oldUser != null && oldUser.phoneNumber != user.phoneNumber) {
      final oldQuotesKey = _getDownloadedQuotesKey(oldUser.phoneNumber);
      await prefs.remove(oldQuotesKey);
    }

    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<UserModel?> getUser() async {
    UserModel? user;
    final prefs = await SharedPreferences.getInstance();
    final oldUserData = prefs.getString(_userKey);
    UserModel? oldUser;
    
    if (oldUserData != null) {
      try {
        oldUser = UserModel.fromJson(jsonDecode(oldUserData));
      } catch (e) {
        oldUser = null;
      }
    }
    
    if (ApiService.isAuthenticated) {
      try {
        user = await ApiService.getUserProfile();
        if (user != null) {
          if (oldUser != null && oldUser.phoneNumber != user.phoneNumber) {
            final oldQuotesKey = _getDownloadedQuotesKey(oldUser.phoneNumber);
            await prefs.remove(oldQuotesKey);
          }

          await prefs.setString(_userKey, jsonEncode(user.toJson()));
          return user;
        }
      } catch (e) {
        print('Error fetching user from backend: $e');
      }
    }

    if (oldUserData != null) {
      user = UserModel.fromJson(jsonDecode(oldUserData));
      return user;
    }
    return null;
  }

  Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await ApiService.logout();
  }

  Future<void> saveDownloadedQuote(String quotePath) async {
    final user = await getUser();
    if (user == null) return;

    final file = File(quotePath);
    if (!await file.exists()) {
      print('Quote file does not exist: $quotePath');
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final quotesKey = _getDownloadedQuotesKey(user.phoneNumber);
    final quotes = await getDownloadedQuotes(phoneNumber: user.phoneNumber);
    if (!quotes.contains(quotePath)) {
      quotes.add(quotePath);
      await prefs.setStringList(quotesKey, quotes);
    }
  }

  Future<List<String>> getDownloadedQuotes({String? phoneNumber}) async {
    final prefs = await SharedPreferences.getInstance();
    String? userPhoneNumber = phoneNumber;
    
    if (userPhoneNumber == null) {
      final user = await getUser();
      if (user == null) return [];
      userPhoneNumber = user.phoneNumber;
    }

    final quotesKey = _getDownloadedQuotesKey(userPhoneNumber);
    final quotes = prefs.getStringList(quotesKey) ?? [];
    
    final validQuotes = <String>[];
    for (final quotePath in quotes) {
      final file = File(quotePath);
      if (await file.exists()) {
        validQuotes.add(quotePath);
      }
    }
    
    if (validQuotes.length != quotes.length) {
      await prefs.setStringList(quotesKey, validQuotes);
    }
    
    return validQuotes;
  }

  Future<bool> isLoggedIn() async {
    return ApiService.isAuthenticated || (await getUser()) != null;
  }
}
