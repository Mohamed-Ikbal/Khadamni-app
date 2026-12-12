import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';

/// Error with a message that is safe to show to the user.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.isNetworkError = false});

  final String message;
  final int? statusCode;
  final bool isNetworkError;

  @override
  String toString() => message;
}

/// A file picked on the device, ready to upload.
class UploadFile {
  UploadFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;

  int get sizeInBytes => bytes.length;
}

/// JSON-over-HTTP client for the Khadamni backend. Sends the login token
/// automatically and reports expired sessions through [onUnauthorized].
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  final http.Client _http = http.Client();
  static const Duration _timeout = Duration(seconds: 20);

  /// Returns the current login token, or null when signed out (set up in main.dart).
  String? Function()? tokenProvider;

  /// Called when the server rejects our token (set up in app.dart).
  void Function()? onUnauthorized;

  String? get _token => tokenProvider?.call();

  Uri _uri(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('${AppConfig.baseUrl}$path');
    final cleaned = {...?query}..removeWhere((_, v) => v.isEmpty);
    return cleaned.isEmpty ? uri : uri.replace(queryParameters: cleaned);
  }

  Map<String, String> _headers({bool json = false}) => {
        if (json) 'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send(() => _http.get(_uri(path, query), headers: _headers()));

  Future<dynamic> post(String path, [Map<String, dynamic>? body]) => _send(() => _http.post(
        _uri(path),
        headers: _headers(json: true),
        body: jsonEncode(body ?? const {}),
      ));

  Future<dynamic> put(String path, Map<String, dynamic> body) => _send(() => _http.put(
        _uri(path),
        headers: _headers(json: true),
        body: jsonEncode(body),
      ));

  Future<dynamic> patch(String path, Map<String, dynamic> body) => _send(() => _http.patch(
        _uri(path),
        headers: _headers(json: true),
        body: jsonEncode(body),
      ));

  Future<dynamic> delete(String path) => _send(() => _http.delete(_uri(path), headers: _headers()));

  Future<dynamic> postMultipart(
    String path, {
    Map<String, String> fields = const {},
    required Map<String, UploadFile> files,
  }) {
    return _send(() async {
      final request = http.MultipartRequest('POST', _uri(path))
        ..headers.addAll(_headers())
        ..fields.addAll(fields);
      files.forEach((field, file) {
        request.files.add(http.MultipartFile.fromBytes(field, file.bytes, filename: file.name));
      });
      return http.Response.fromStream(await _http.send(request));
    });
  }

  Future<dynamic> _send(Future<http.Response> Function() call) async {
    final hadToken = _token != null;
    http.Response res;
    try {
      res = await call().timeout(_timeout);
    } on TimeoutException {
      throw ApiException('The server took too long to respond.', isNetworkError: true);
    } catch (_) {
      throw ApiException(
        'Could not reach the server. Check your connection.',
        isNetworkError: true,
      );
    }

    final dynamic data = res.bodyBytes.isEmpty ? null : _tryDecode(res.bodyBytes);
    if (res.statusCode >= 200 && res.statusCode < 300) return data;

    if (res.statusCode == 401 && hadToken) onUnauthorized?.call();
    final message = (data is Map && data['error'] is String)
        ? data['error'] as String
        : 'Something went wrong (${res.statusCode}).';
    throw ApiException(message, statusCode: res.statusCode);
  }

  dynamic _tryDecode(Uint8List bytes) {
    try {
      return jsonDecode(utf8.decode(bytes, allowMalformed: true));
    } catch (_) {
      return null;
    }
  }
}
