import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  ApiException(this.message, [this.status = 400]);
  final String message;
  final int status;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({this.baseUrl = 'https://rent-ledger.soofra.com/API/index.php'});

  final String baseUrl;
  String? sessionId;
  String? csrf;

  Map<String, String> _headers() => {
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json',
        if (sessionId != null && sessionId!.isNotEmpty) 'X-Rent-Session': sessionId!,
        if (csrf != null && csrf!.isNotEmpty) 'X-CSRF-Token': csrf!,
      };

  static const _timeout = Duration(seconds: 25);

  Future<Map<String, dynamic>> get(String action, [Map<String, String>? query]) async {
    final params = {'action': action, ...?query};
    final uri = Uri.parse(baseUrl).replace(queryParameters: params);
    try {
      final response = await http.get(uri, headers: _headers()).timeout(_timeout);
      return _decode(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('تعذّر الاتصال بالخادم: $e');
    }
  }

  Future<Map<String, dynamic>> post(String action, [Map<String, dynamic>? body]) async {
    final payload = {'action': action, 'csrf': csrf, ...?body};
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: _headers(),
        body: jsonEncode(payload),
      ).timeout(_timeout);
      return _decode(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('تعذّر الاتصال بالخادم: $e');
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> json;
    try {
      json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException('تعذّر قراءة رد الخادم.', response.statusCode);
    }
    if (json['sessionId'] is String) sessionId = json['sessionId'] as String;
    if (json['csrf'] is String) csrf = json['csrf'] as String;
    if (response.statusCode >= 400) {
      throw ApiException((json['error'] as String?) ?? 'تعذّر إتمام الطلب.', response.statusCode);
    }
    return json;
  }
}
