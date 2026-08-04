import 'dart:convert';

import 'package:http/http.dart' as http;

import '../local/secure_storage_service.dart';

/// Base URL for the NeoBank REST API. Point this at the local WAMP server
/// during development and swap to the production URL before deploying.
const String apiBaseUrl = 'https://app.achetermoi.com/neobank/api.php';
// const String apiBaseUrl = 'http://10.69.157.106/neobank/api.php';

class ApiException implements Exception {
  final String message;
  final int statusCode;
  const ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}

/// Thin wrapper around the single-file PHP API. Attaches the bearer token
/// from secure storage automatically when present.
class ApiClient {
  ApiClient({SecureStorageService? secureStorageService})
      : _secureStorageService = secureStorageService ?? SecureStorageService.instance;

  final SecureStorageService _secureStorageService;

  Uri _uri(String action) => Uri.parse('$apiBaseUrl?action=$action');

  Future<Map<String, String>> _headers() async {
    final token = await _secureStorageService.readToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> get(String action) async {
    final response = await http.get(_uri(action), headers: await _headers());
    return _decode(response);
  }

  Future<Map<String, dynamic>> post(String action, Map<String, dynamic> body) async {
    final response = await http.post(
      _uri(action),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return _decode(response);
  }

  Map<String, dynamic> _decode(http.Response response) {
    final Map<String, dynamic> data = response.body.isEmpty ? {} : jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = data['error'] as String? ?? 'Request failed (${response.statusCode})';
      throw ApiException(message, response.statusCode);
    }
    return data;
  }
}
