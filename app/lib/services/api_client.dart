
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool isNetwork;

  const ApiException(
    this.message, {
    this.statusCode,
    this.isNetwork = false,
  });

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({String? baseUrl})
      : baseUrl = baseUrl ?? defaultBaseUrl();

  String baseUrl;
  String? token;

  void Function()? onUnauthorized;

  final http.Client _client = http.Client();

  static String defaultBaseUrl() {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }

    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:8000';
      }
    } catch (_) {}

    return 'http://127.0.0.1:8000';
  }

  Future<dynamic> get(
    String path, {
    Map<String, String>? query,
  }) {
    return _send('GET', path, query: query);
  }

  Future<dynamic> post(
    String path, {
    Object? body,
  }) {
    return _send('POST', path, body: body ?? const {});
  }

  Future<dynamic> put(
    String path, {
    Object? body,
  }) {
    return _send('PUT', path, body: body ?? const {});
  }

  Future<dynamic> delete(String path) {
    return _send('DELETE', path);
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) async {
    final http.Response response;

    try {
      var uri = Uri.parse('$baseUrl$path');

      if (query != null && query.isNotEmpty) {
        uri = uri.replace(queryParameters: query);
      }

      final request = http.Request(method, uri);

      request.headers['Accept'] = 'application/json';

      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      if (body != null) {
        request.headers['Content-Type'] = 'application/json';
        request.body = jsonEncode(body);
      }

      final streamedResponse = await _client
          .send(request)
          .timeout(const Duration(seconds: 15));

      response = await http.Response.fromStream(streamedResponse);

    } on TimeoutException {
      throw const ApiException(
        'The server took too long to respond. Check that it is running.',
        isNetwork: true,
      );

    } on SocketException {
      throw const ApiException(
        'Cannot reach the server. Check the API address.',
        isNetwork: true,
      );

    } on http.ClientException {
      throw const ApiException(
        'Cannot reach the server. Check the API address and browser connection.',
        isNetwork: true,
      );

    } on FormatException {
      throw const ApiException(
        'The API address is invalid. Check Settings.',
        isNetwork: true,
      );
    }

    final data = _decode(response);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    if (response.statusCode == 401 && token != null) {
      onUnauthorized?.call();
    }

    throw ApiException(
      _messageFrom(data, response.statusCode),
      statusCode: response.statusCode,
    );
  }

  dynamic _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) {
      return null;
    }

    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      return null;
    }
  }

  String _messageFrom(dynamic body, int status) {
    if (body is Map && body['detail'] != null) {
      final detail = body['detail'];

      if (detail is String && detail.isNotEmpty) {
        return detail;
      }

      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;

        if (first is Map && first['msg'] != null) {
          return first['msg'].toString();
        }
      }
    }

    if (status == 401) {
      return 'Your session has expired. Please sign in again.';
    }

    if (status == 404) {
      return 'Not found.';
    }

    if (status >= 500) {
      return 'The server had a problem. Please try again.';
    }

    return 'Request failed ($status).';
  }
}
