import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';

/// Thrown when the server (or the demo backend) rejects a request.
class ApiException implements Exception {
  ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class UserSession {
  const UserSession({required this.id, required this.email});
  final String id;
  final String email;
}

class PassportRequest {
  const PassportRequest({
    required this.reference,
    required this.kind,
    required this.center,
    required this.type,
    required this.createdAt,
    this.status = 'Pending payment',
  });

  final String reference;
  final String kind; // "New passport" or "Renewal"
  final String center;
  final String type;
  final DateTime createdAt;
  final String status;

  Map<String, dynamic> toJson() => {
        'reference': reference,
        'kind': kind,
        'center': center,
        'type': type,
        'createdAt': createdAt.toIso8601String(),
        'status': status,
      };

  factory PassportRequest.fromJson(Map<String, dynamic> json) =>
      PassportRequest(
        reference: '${json['reference'] ?? json['id'] ?? ''}',
        kind: '${json['kind'] ?? 'Request'}',
        center: '${json['center'] ?? json['choose_the_center'] ?? ''}',
        type: '${json['type'] ?? json['typee'] ?? ''}',
        createdAt:
            DateTime.tryParse('${json['createdAt'] ?? ''}') ?? DateTime.now(),
        status: '${json['status'] ?? 'Pending payment'}',
      );
}

/// Single entry point for every backend call in the app.
///
/// In demo mode ([AppConfig.useMockApi]) all data is stored locally so the
/// app can be run and presented without the original server.
class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  static const _timeout = Duration(seconds: 20);
  final _random = Random.secure();

  // ---------------------------------------------------------------------------
  // Session
  // ---------------------------------------------------------------------------

  Future<void> saveSession(UserSession session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userId', session.id);
    await prefs.setString('email', session.email);
  }

  Future<UserSession?> currentSession() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('userId');
    final email = prefs.getString('email');
    if (id == null || email == null) return null;
    return UserSession(id: id, email: email);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    await prefs.remove('email');
  }

  // ---------------------------------------------------------------------------
  // Auth
  // ---------------------------------------------------------------------------

  Future<void> register({
    required String nationalId,
    required String phone,
    required String email,
    required String password,
  }) async {
    if (AppConfig.useMockApi) {
      final users = await _mockUsers();
      if (users.any((u) => u['email'] == email)) {
        throw ApiException('An account with this email already exists.');
      }
      users.add({
        'id': '${users.length + 1}',
        'id_national': nationalId,
        'phone': phone,
        'email': email,
        'pass': password,
      });
      await _saveMockUsers(users);
      return;
    }

    final data = await _post('registration.php', {
      'id_national': nationalId,
      'phone': phone,
      'email': email,
      'pass': password,
    });
    final status = data is Map ? data['StatusCode'] : null;
    if ('$status' != '200') {
      throw ApiException('Registration failed. Please try again.');
    }
  }

  Future<UserSession> login(String email, String password) async {
    if (AppConfig.useMockApi) {
      final users = await _mockUsers();
      Map<String, dynamic>? user;
      for (final u in users) {
        if (u['email'] == email && u['pass'] == password) {
          user = u;
          break;
        }
      }
      if (user == null) {
        throw ApiException('The email or password is incorrect.');
      }
      return UserSession(id: '${user['id']}', email: '${user['email']}');
    }

    final data =
        await _post('login.php', {'email': email, 'password': password});
    final id = data is Map ? data['id'] : null;
    if (id == null) {
      throw ApiException('The email or password is incorrect.');
    }
    return UserSession(id: '$id', email: '${data['email'] ?? email}');
  }

  Future<void> resetPassword(String phone, String newPassword) async {
    if (AppConfig.useMockApi) {
      final users = await _mockUsers();
      final index = users.indexWhere((u) => u['phone'] == phone);
      if (index == -1) {
        throw ApiException('No account is registered with this phone number.');
      }
      users[index]['pass'] = newPassword;
      await _saveMockUsers(users);
      return;
    }
    await _post('reset_password.php', {'phone': phone, 'pass': newPassword});
  }

  // ---------------------------------------------------------------------------
  // OTP
  // ---------------------------------------------------------------------------

  String generateOtp() => '${1000 + _random.nextInt(9000)}';

  /// Sends [code] by SMS when an SMS gateway is configured.
  /// Returns false when the code could not be sent (e.g. demo mode), in which
  /// case the UI shows the code on screen instead.
  Future<bool> sendOtp(String phone, String code) async {
    if (AppConfig.useMockApi || !AppConfig.smsConfigured) {
      print('[demo] OTP for $phone is $code');
      return false;
    }
    final uri = Uri.parse(AppConfig.smsApiUrl).replace(queryParameters: {
      'action': 'send-sms',
      'api_key': AppConfig.smsApiKey,
      'to': phone,
      'from': AppConfig.smsSender,
      'sms': 'Your verification code is: $code',
    });
    try {
      final response = await http.get(uri).timeout(_timeout);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Passport requests
  // ---------------------------------------------------------------------------

  Future<PassportRequest> submitNewPassport({
    required String firstName,
    required String secondName,
    required String thirdName,
    required String fourthName,
    required String nationalId,
    required String phone,
    required String center,
    required String type,
  }) async {
    if (!AppConfig.useMockApi) {
      await _post('newpassport.php', {
        'first_Name': firstName,
        'second_Name': secondName,
        'third_Name': thirdName,
        'fourth_Name': fourthName,
        'id_national': nationalId,
        'phone_Number': phone,
        'center': center,
        'typee': type,
      });
    }
    return _storeRequest('New passport', center, type);
  }

  Future<PassportRequest> submitRenewal({
    required String oldPassportNumber,
    required String oldPassportDate,
    required String center,
    required String type,
  }) async {
    if (!AppConfig.useMockApi) {
      await _post('passport_renwal.php', {
        'number_Oldpassport': oldPassportNumber,
        'date_Of_Create_Oldpassport': oldPassportDate,
        'choose_the_center': center,
        'choose_the_type_passport': type,
      });
    }
    return _storeRequest('Renewal', center, type);
  }

  /// Requests made from this device (and, with a real server, the server's
  /// list for the current user).
  Future<List<PassportRequest>> getRequests() async {
    final local = await _localRequests();
    if (AppConfig.useMockApi) return local;

    final session = await currentSession();
    try {
      final uri = _uri('getdata.php')
          .replace(queryParameters: {'user_id': session?.id ?? ''});
      final response = await http.get(uri).timeout(_timeout);
      final data = jsonDecode(response.body);
      if (data is List) {
        return data
            .whereType<Map>()
            .map((e) => PassportRequest.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (_) {
      // Fall back to the requests stored on this device.
    }
    return local;
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Uri _uri(String endpoint) => Uri.parse('${AppConfig.apiBaseUrl}/$endpoint');

  Future<dynamic> _post(String endpoint, Map<String, String> body) async {
    final http.Response response;
    try {
      response = await http.post(_uri(endpoint), body: body).timeout(_timeout);
    } catch (_) {
      throw ApiException('Could not reach the server. Check your connection.');
    }
    if (response.statusCode >= 400) {
      throw ApiException('Server error (${response.statusCode}).');
    }
    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw ApiException('Unexpected response from the server.');
    }
  }

  Future<PassportRequest> _storeRequest(
      String kind, String center, String type) async {
    final session = await currentSession();
    // Payment reference: user id + random 5-digit number (as in the original).
    final reference =
        '${session?.id ?? '0'}${10000 + _random.nextInt(90000)}';
    final request = PassportRequest(
      reference: reference,
      kind: kind,
      center: center,
      type: type,
      createdAt: DateTime.now(),
    );
    final prefs = await SharedPreferences.getInstance();
    final list = await _localRequests();
    list.insert(0, request);
    await prefs.setString(
        'requests', jsonEncode(list.map((r) => r.toJson()).toList()));
    return request;
  }

  Future<List<PassportRequest>> _localRequests() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('requests');
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List;
    return decoded
        .map((e) => PassportRequest.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<Map<String, dynamic>>> _mockUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('mock_users');
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<void> _saveMockUsers(List<Map<String, dynamic>> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mock_users', jsonEncode(users));
  }
}
