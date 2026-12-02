import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_endpoints.dart';
import 'api_exceptions.dart';

/// Session context required to authorize Odoo Sales REST API requests.
class ApiAuthContext {
  const ApiAuthContext({
    required this.baseUrl,
    required this.sessionId,
    required this.database,
    required this.companyId,
    this.userId,
    this.userName,
  });

  final String baseUrl;
  final String sessionId;
  final String database;
  final int companyId;
  final int? userId;
  final String? userName;
}

/// Shared HTTP client for Aura Luxe's Odoo 19 Sales REST API.
///
/// Centralizes base URL configuration, required authentication/ngrok headers,
/// JSON envelope parsing, and uniform error handling without logging tokens.
class ApiClient {
  ApiClient({
    http.Client? httpClient,
    String baseUrl = ApiEndpoints.defaultBaseUrl,
    this._timeout = const Duration(seconds: 25),
    this._onUnauthorized,
  })  : _httpClient = httpClient ?? http.Client(),
        _baseUrl = ApiEndpoints.normalizeBaseUrl(baseUrl);

  final http.Client _httpClient;
  final Duration _timeout;
  void Function()? _onUnauthorized;

  String _baseUrl;
  ApiAuthContext? _authContext;

  String get baseUrl => _baseUrl;
  ApiAuthContext? get authContext => _authContext;

  void setOnUnauthorized(void Function()? callback) {
    _onUnauthorized = callback;
  }

  void updateBaseUrl(String baseUrl) {
    final String normalized = ApiEndpoints.normalizeBaseUrl(baseUrl);
    if (normalized.isNotEmpty) {
      _baseUrl = normalized;
    }
  }

  void setAuthContext(ApiAuthContext? context) {
    _authContext = context;
    if (context != null && context.baseUrl.trim().isNotEmpty) {
      _baseUrl = ApiEndpoints.normalizeBaseUrl(context.baseUrl);
    }
  }

  void clearAuthContext() {
    _authContext = null;
  }

  Map<String, String> buildHeaders({
    bool includeJsonContentType = true,
    String? overrideDatabase,
  }) {
    final Map<String, String> headers = <String, String>{
      'Accept': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };

    if (includeJsonContentType) {
      headers['Content-Type'] = 'application/json';
    }

    final ApiAuthContext? auth = _authContext;
    if (auth != null) {
      if (auth.sessionId.isNotEmpty) {
        headers['X-Session-Id'] = auth.sessionId;
      }
      if (auth.database.isNotEmpty) {
        headers['X-Odoo-Database'] = auth.database;
      }
      if (auth.companyId > 0) {
        headers['X-Company-Id'] = auth.companyId.toString();
      }
    }

    if (overrideDatabase != null && overrideDatabase.trim().isNotEmpty) {
      headers['X-Odoo-Database'] = overrideDatabase.trim();
    }

    return headers;
  }

  Uri buildUri(String path, [Map<String, String>? queryParameters]) {
    final String normalizedPath = path.startsWith('/') ? path : '/$path';
    final Uri uri = Uri.parse('$_baseUrl$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }
    return uri.replace(
      queryParameters: <String, String>{
        ...uri.queryParameters,
        ...queryParameters,
      },
    );
  }

  Future<dynamic> get(
    String path, {
    Map<String, String>? queryParameters,
    bool requireAuth = true,
  }) {
    return _send(
      method: 'GET',
      path: path,
      queryParameters: queryParameters,
      requireAuth: requireAuth,
    );
  }

  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
    String? overrideDatabase,
    bool requireAuth = true,
  }) {
    return _send(
      method: 'POST',
      path: path,
      body: body,
      queryParameters: queryParameters,
      overrideDatabase: overrideDatabase,
      requireAuth: requireAuth,
    );
  }

  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
    bool requireAuth = true,
  }) {
    return _send(
      method: 'PUT',
      path: path,
      body: body,
      queryParameters: queryParameters,
      requireAuth: requireAuth,
    );
  }

  Future<dynamic> delete(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
    bool requireAuth = true,
  }) {
    return _send(
      method: 'DELETE',
      path: path,
      body: body,
      queryParameters: queryParameters,
      requireAuth: requireAuth,
    );
  }

  Future<dynamic> _send({
    required String method,
    required String path,
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
    String? overrideDatabase,
    required bool requireAuth,
  }) async {
    if (requireAuth && _authContext == null) {
      _onUnauthorized?.call();
      throw UnauthorizedException(endpoint: path);
    }

    final Uri uri = buildUri(path, queryParameters);
    final Map<String, String> headers = buildHeaders(
      includeJsonContentType: true,
      overrideDatabase: overrideDatabase,
    );
    final String? encodedBody = body != null ? jsonEncode(body) : null;

    http.Response response;
    try {
      switch (method) {
        case 'GET':
          response = await _httpClient.get(uri, headers: headers).timeout(_timeout);
        case 'POST':
          response = await _httpClient
              .post(uri, headers: headers, body: encodedBody)
              .timeout(_timeout);
        case 'PUT':
          response = await _httpClient
              .put(uri, headers: headers, body: encodedBody)
              .timeout(_timeout);
        case 'DELETE':
          response = await _httpClient
              .delete(uri, headers: headers, body: encodedBody)
              .timeout(_timeout);
        default:
          throw ApiException(
            message: 'Unsupported HTTP method: $method',
            endpoint: path,
          );
      }
    } on TimeoutException {
      throw ApiException(
        message: 'Request timed out while contacting the server.',
        endpoint: path,
        isTimeout: true,
      );
    } on SocketException {
      throw ApiException(
        message: 'Unable to connect to the server. Check your internet connection or server URL.',
        endpoint: path,
        isNetworkError: true,
      );
    } on http.ClientException catch (error) {
      throw ApiException(
        message: 'Network error: ${error.message}',
        endpoint: path,
        isNetworkError: true,
      );
    }

    return _handleResponse(response, path, triggerUnauthorizedHook: requireAuth);
  }

  dynamic _handleResponse(
    http.Response response,
    String endpoint, {
    required bool triggerUnauthorizedHook,
  }) {
    final int statusCode = response.statusCode;
    final String rawBody = response.body.trim();

    Map<String, dynamic>? envelope;
    if (rawBody.isNotEmpty) {
      try {
        final dynamic decoded = jsonDecode(rawBody);
        if (decoded is Map<String, dynamic>) {
          envelope = decoded;
        } else if (decoded is Map) {
          envelope = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {
        envelope = null;
      }
    }

    final String? apiStatus =
        envelope != null ? ApiJson.asString(envelope['status']) : null;
    final String apiMessage =
        envelope != null ? ApiJson.asString(envelope['message']) : '';

    if (statusCode == 401) {
      if (triggerUnauthorizedHook) {
        _authContext = null;
        _onUnauthorized?.call();
      }
      throw UnauthorizedException(
        message: apiMessage.isNotEmpty
            ? apiMessage
            : (triggerUnauthorizedHook
                ? 'Session expired or unauthorized. Please sign in again.'
                : 'Invalid username or password.'),
        endpoint: endpoint,
      );
    }

    if (statusCode < 200 || statusCode >= 300 || apiStatus == 'error') {
      final String fallbackMessage = switch (statusCode) {
        400 => 'Invalid request parameters.',
        403 => 'You do not have permission to perform this action.',
        404 => 'Requested resource or database was not found.',
        >= 500 => 'Odoo server error ($statusCode). Please try again.',
        _ => 'Request failed with HTTP status $statusCode.',
      };
      throw ApiException(
        message: apiMessage.isNotEmpty ? apiMessage : fallbackMessage,
        statusCode: statusCode,
        endpoint: endpoint,
      );
    }

    if (envelope == null) {
      throw ApiException(
        message: 'Unexpected non-JSON response from server.',
        statusCode: statusCode,
        endpoint: endpoint,
      );
    }

    return envelope['data'];
  }

  void dispose() {
    _httpClient.close();
  }
}
