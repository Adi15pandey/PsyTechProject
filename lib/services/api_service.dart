import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';

class ApiService {
  static const String baseUrl = 'https://psytech-backend.onrender.com';
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static String? _accessToken;
  static String? _refreshToken;

  static Future<void> initialize() async {
    _accessToken = await _storage.read(key: _accessTokenKey);
    _refreshToken = await _storage.read(key: _refreshTokenKey);
  }

  static Future<void> saveTokens(String accessToken, String refreshToken) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  static Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }

  static bool get isAuthenticated => _accessToken != null;

  static Future<Map<String, dynamic>> _request(
    String endpoint, {
    String method = 'GET',
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool isMultipart = false,
    http.MultipartRequest? multipartRequest,
    bool requiresAuth = false,
  }) async {
    try {
      final url = Uri.parse('$baseUrl$endpoint');
      http.Response response;

      if (isMultipart && multipartRequest != null) {
        if (requiresAuth && _accessToken != null) {
          multipartRequest.headers['Authorization'] = 'Bearer $_accessToken';
        }
        final streamedResponse = await multipartRequest.send().timeout(
          const Duration(seconds: 30),
        );
        response = await http.Response.fromStream(streamedResponse);
      } else {
        final requestHeaders = <String, String>{
          'Content-Type': 'application/json',
          if (requiresAuth && _accessToken != null)
            'Authorization': 'Bearer $_accessToken',
          ...?headers,
        };

        if (method == 'GET') {
          response = await http.get(url, headers: requestHeaders).timeout(
            const Duration(seconds: 30),
          );
        } else if (method == 'POST') {
          response = await http.post(
            url,
            headers: requestHeaders,
            body: body != null ? jsonEncode(body) : null,
          ).timeout(
            const Duration(seconds: 30),
          );
        } else if (method == 'PUT') {
          response = await http.put(
            url,
            headers: requestHeaders,
            body: body != null ? jsonEncode(body) : null,
          ).timeout(
            const Duration(seconds: 30),
          );
        } else {
          throw Exception('Unsupported HTTP method: $method');
        }
      }

      Map<String, dynamic> responseData;
      try {
        responseData = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (e) {
        throw Exception('Invalid JSON response: ${response.body}');
      }

      if (response.statusCode == 401 && requiresAuth && _refreshToken != null) {
        final refreshed = await refreshAccessToken();
        if (refreshed) {
          return await _request(
            endpoint,
            method: method,
            body: body,
            headers: headers,
            isMultipart: isMultipart,
            multipartRequest: multipartRequest,
            requiresAuth: requiresAuth,
          );
        } else {
          await clearTokens();
          throw Exception('Session expired. Please login again.');
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return responseData;
      } else {
        final errorMsg = responseData['error'] ?? responseData['message'] ?? 'Request failed';
        throw Exception('API Error (${response.statusCode}): $errorMsg');
      }
    } on FormatException catch (e) {
      throw Exception('JSON parsing error: ${e.message}');
    } on http.ClientException catch (e) {
      throw Exception('Network connection error: ${e.message}');
    } on TimeoutException {
      throw Exception('Request timeout - server is taking too long to respond. Please try again.');
    } catch (e) {
      throw Exception('Network error: ${e.toString()}');
    }
  }

  static Future<bool> refreshAccessToken() async {
    if (_refreshToken == null) {
      return false;
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/refresh-token'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': _refreshToken}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        await saveTokens(
          data['accessToken'] as String,
          data['refreshToken'] as String,
        );
        return true;
      }

      await clearTokens();
      return false;
    } catch (e) {
      await clearTokens();
      return false;
    }
  }

  static Future<Map<String, dynamic>> sendOTP(String phoneNumber) async {
    return await _request(
      '/api/auth/send-otp',
      method: 'POST',
      body: {'phoneNumber': phoneNumber},
    );
  }

  static Future<Map<String, dynamic>> verifyOTP(
    String phoneNumber,
    String otp,
  ) async {
    final response = await _request(
      '/api/auth/verify-otp',
      method: 'POST',
      body: {'phoneNumber': phoneNumber, 'otp': otp},
    );

    if (response['success'] == true &&
        response['accessToken'] != null &&
        response['refreshToken'] != null) {
      await saveTokens(
        response['accessToken'] as String,
        response['refreshToken'] as String,
      );
    }

    return response;
  }

  static Future<bool> logout() async {
    try {
      final headers = <String, String>{
        'Content-Type': 'application/json',
      };

      if (_accessToken != null) {
        headers['Authorization'] = 'Bearer $_accessToken';
      }

      final body = <String, dynamic>{};
      if (_refreshToken != null) {
        body['refreshToken'] = _refreshToken;
      }

      await http.post(
        Uri.parse('$baseUrl/api/auth/logout'),
        headers: headers,
        body: jsonEncode(body),
      ).timeout(
        const Duration(seconds: 30),
      );
    } catch (e) {
      print('Logout error: $e');
    }

    await clearTokens();
    return true;
  }

  static String? _getContentType(String fileExtension) {
    switch (fileExtension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      default:
        return null;
    }
  }

  static Future<UserModel?> registerUser(
    UserModel user, {
    File? profileImage,
    File? logo,
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/api/user/register'),
      );

      request.fields['phoneNumber'] = user.phoneNumber;
      if (user.name != null) request.fields['name'] = user.name!;
      if (user.businessName != null) {
        request.fields['businessName'] = user.businessName!;
      }
      request.fields['purpose'] = user.purpose.toString().split('.').last;
      request.fields['showDate'] = user.showDate.toString();
      request.fields['language'] = 'english';

      if (profileImage != null && await profileImage.exists()) {
        final fileName = profileImage.path.split('/').last;
        final fileExtension = fileName.split('.').last.toLowerCase();
        final fileSize = await profileImage.length();
        const maxSize = 5 * 1024 * 1024;
        final contentType = _getContentType(fileExtension);
        
        if (['jpeg', 'jpg', 'png', 'gif', 'webp'].contains(fileExtension) && 
            fileSize <= maxSize && 
            contentType != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'profileImage',
              profileImage.path,
              filename: fileName,
              contentType: http.MediaType.parse(contentType),
            ),
          );
        }
      }
      if (logo != null && await logo.exists()) {
        final fileName = logo.path.split('/').last;
        final fileExtension = fileName.split('.').last.toLowerCase();
        final fileSize = await logo.length();
        const maxSize = 5 * 1024 * 1024;
        final contentType = _getContentType(fileExtension);
        
        if (['jpeg', 'jpg', 'png', 'gif', 'webp'].contains(fileExtension) && 
            fileSize <= maxSize && 
            contentType != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'logo',
              logo.path,
              filename: fileName,
              contentType: http.MediaType.parse(contentType),
            ),
          );
        }
      }

      final response = await _request(
        '/api/user/register',
        method: 'POST',
        isMultipart: true,
        multipartRequest: request,
        requiresAuth: true,
      );

      if (response['success'] == true && response['user'] != null) {
        return UserModel.fromJson(response['user'] as Map<String, dynamic>);
      }

      return null;
    } catch (e) {
      print('Error registering user: $e');
      return null;
    }
  }

  static Future<UserModel?> getUserProfile() async {
    try {
      final response = await _request(
        '/api/user/me',
        method: 'GET',
        requiresAuth: true,
      );

      if (response['success'] == true && response['user'] != null) {
        return UserModel.fromJson(response['user'] as Map<String, dynamic>);
      }

      return null;
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }

  static Future<UserModel?> updateUserProfile(
    UserModel user, {
    File? profileImage,
    File? logo,
  }) async {
    try {
      final request = http.MultipartRequest(
        'PUT',
        Uri.parse('$baseUrl/api/user/me'),
      );

      if (user.name != null) request.fields['name'] = user.name!;
      if (user.businessName != null) {
        request.fields['businessName'] = user.businessName!;
      }
      request.fields['showDate'] = user.showDate.toString();
      request.fields['language'] = 'english';

      if (profileImage != null && await profileImage.exists()) {
        final fileName = profileImage.path.split('/').last;
        final fileExtension = fileName.split('.').last.toLowerCase();
        final fileSize = await profileImage.length();
        const maxSize = 5 * 1024 * 1024;
        final contentType = _getContentType(fileExtension);
        
        if (['jpeg', 'jpg', 'png', 'gif', 'webp'].contains(fileExtension) && 
            fileSize <= maxSize && 
            contentType != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'profileImage',
              profileImage.path,
              filename: fileName,
              contentType: http.MediaType.parse(contentType),
            ),
          );
        }
      }
      if (logo != null && await logo.exists()) {
        final fileName = logo.path.split('/').last;
        final fileExtension = fileName.split('.').last.toLowerCase();
        final fileSize = await logo.length();
        const maxSize = 5 * 1024 * 1024;
        final contentType = _getContentType(fileExtension);
        
        if (['jpeg', 'jpg', 'png', 'gif', 'webp'].contains(fileExtension) && 
            fileSize <= maxSize && 
            contentType != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'logo',
              logo.path,
              filename: fileName,
              contentType: http.MediaType.parse(contentType),
            ),
          );
        }
      }

      final response = await _request(
        '/api/user/me',
        method: 'PUT',
        isMultipart: true,
        multipartRequest: request,
        requiresAuth: true,
      );

      if (response['success'] == true && response['user'] != null) {
        return UserModel.fromJson(response['user'] as Map<String, dynamic>);
      }

      return null;
    } catch (e) {
      print('Error updating user profile: $e');
      return null;
    }
  }

  static Future<bool> checkHealth() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/health'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}

