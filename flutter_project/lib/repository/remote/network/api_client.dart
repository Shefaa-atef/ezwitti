// AI-assisted change: JSON client for the Express API. Sends the signed-in user's token and turns { error } responses into FlowFailure (business rules) or ApiException (everything else).
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../features/meal_sponsorships/domain/models/meal_code.dart';

/// A failure that is not a meal-flow rule: `offline`, `unauthorized`,
/// `notConfigured`, `forbidden`, `profileMissing`, `assistantBusy`,
/// `serverError`, ...
class ApiException implements Exception {
  const ApiException(this.code, {this.status});
  final String code;
  final int? status;
  @override
  String toString() => 'ApiException($code, $status)';
}

class ApiClient {
  ApiClient({
    required this.baseUrl,
    required this.token,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 20),
  }) : _http = httpClient ?? http.Client();

  final String baseUrl;

  /// The current Supabase access token, or null when signed out.
  final String? Function() token;
  final Duration timeout;
  final http.Client _http;

  Future<dynamic> get(String path) => _send('GET', path);
  Future<dynamic> post(String path, [Object? body]) =>
      _send('POST', path, body);
  Future<dynamic> put(String path, Object? body) => _send('PUT', path, body);
  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(String method, String path, [Object? body]) async {
    final request = http.Request(method, Uri.parse('$baseUrl$path'))
      ..headers['accept'] = 'application/json';
    final accessToken = token();
    if (accessToken != null) {
      request.headers['authorization'] = 'Bearer $accessToken';
    }
    if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await _http.send(request).timeout(timeout),
      );
    } on TimeoutException {
      throw const ApiException('offline');
    } on http.ClientException {
      throw const ApiException('offline');
    }
    final text = utf8.decode(response.bodyBytes);
    final decoded = text.isEmpty ? null : _tryDecode(text);
    if (response.statusCode >= 400) {
      final code = decoded is Map && decoded['error'] is String
          ? decoded['error'] as String
          : 'serverError';
      final flow = FlowError.values.where((e) => e.name == code).firstOrNull;
      if (flow != null) throw FlowFailure(flow);
      throw ApiException(code, status: response.statusCode);
    }
    return decoded;
  }

  static Object? _tryDecode(String text) {
    try {
      return jsonDecode(text);
    } on FormatException {
      return null;
    }
  }
}
