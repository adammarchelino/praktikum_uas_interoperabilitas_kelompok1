import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
}

class ApiClient {
  ApiClient({required this.baseUrl, http.Client? client})
    : _client = client ?? http.Client();

  final Uri baseUrl;
  final http.Client _client;

  Future<Object?> get(String path, {String? token}) =>
      _request('GET', path, token: token);

  Future<Object?> post(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) => _request('POST', path, body: body, token: token);

  Future<Object?> _request(
    String method,
    String path, {
    String? token,
    Map<String, dynamic>? body,
  }) async {
    final request =
        http.Request(
            method,
            baseUrl.replace(
              pathSegments: [
                ...baseUrl.pathSegments.where((segment) => segment.isNotEmpty),
                ...path.split('/'),
              ],
            ),
          )
          ..followRedirects = false
          ..headers['Accept'] = 'application/json';
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const ApiException('Waktu koneksi habis. Coba lagi.');
    } on http.ClientException {
      throw const ApiException('Server API tidak dapat dihubungi.');
    }

    final status = response.statusCode;
    Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw ApiException(
        'Respons API bukan JSON yang valid.',
        statusCode: status,
      );
    }

    final json = apiObject(decoded);
    if (status < 200 || status >= 300 || json['success'] != true) {
      final message = json['message'];
      throw ApiException(
        message is String && message.isNotEmpty ? message : 'Permintaan gagal.',
        statusCode: status,
      );
    }
    return json['data'];
  }

  void close() => _client.close();
}

Map<String, dynamic> apiObject(Object? value) {
  if (value is Map<String, dynamic>) return value;
  throw const ApiException('Format data API tidak sesuai.');
}

List<dynamic> apiList(Object? value) {
  if (value is List<dynamic>) return value;
  throw const ApiException('Format daftar API tidak sesuai.');
}
