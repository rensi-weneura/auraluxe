/// Exception thrown by [ApiClient] and repositories when an API call fails.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.endpoint,
    this.isNetworkError = false,
    this.isTimeout = false,
  });

  final String message;
  final int? statusCode;
  final String? endpoint;
  final bool isNetworkError;
  final bool isTimeout;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() {
    if (statusCode != null && endpoint != null) {
      return 'ApiException($statusCode on $endpoint): $message';
    }
    return message;
  }
}

/// Raised when the backend returns HTTP 401 (expired or invalid session).
class UnauthorizedException extends ApiException {
  const UnauthorizedException({
    super.message = 'Your session has expired. Please sign in again.',
    super.endpoint,
  }) : super(statusCode: 401);
}

/// Safe JSON extraction helpers handling Odoo `false` values on empty fields.
class ApiJson {
  ApiJson._();

  static Map<String, dynamic> asMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return <String, dynamic>{};
  }

  static List<dynamic> asList(dynamic value) {
    if (value is List) {
      return value;
    }
    return const <dynamic>[];
  }

  static String asString(dynamic value, {String fallback = ''}) {
    if (value == null || value is bool) {
      return fallback;
    }
    final String str = value.toString().trim();
    return str.isEmpty ? fallback : str;
  }

  static int asInt(dynamic value, {int fallback = 0}) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value.trim()) ?? fallback;
    }
    return fallback;
  }

  static int? asNullableInt(dynamic value) {
    if (value == null || value is bool) {
      return null;
    }
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value.trim());
    }
    return null;
  }

  static double asDouble(dynamic value, {double fallback = 0.0}) {
    if (value is double) {
      return value;
    }
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value.trim()) ?? fallback;
    }
    return fallback;
  }

  static bool asBool(dynamic value, {bool fallback = false}) {
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    if (value is String) {
      final String lower = value.trim().toLowerCase();
      if (lower == 'true' || lower == '1') {
        return true;
      }
      if (lower == 'false' || lower == '0') {
        return false;
      }
    }
    return fallback;
  }

  static DateTime asDateTime(dynamic value, {DateTime? fallback}) {
    final String raw = asString(value);
    if (raw.isEmpty) {
      return fallback ?? DateTime.now();
    }
    // Odoo dates often arrive as "YYYY-MM-DD HH:MM:SS"
    final String isoCandidate = raw.contains(' ') && !raw.contains('T')
        ? raw.replaceFirst(' ', 'T')
        : raw;
    return DateTime.tryParse(isoCandidate) ?? fallback ?? DateTime.now();
  }
}
