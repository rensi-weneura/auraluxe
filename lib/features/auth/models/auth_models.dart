import '../../../core/network/api_exceptions.dart';

/// Credentials submitted from the Login Screen.
class AuthCredentials {
  const AuthCredentials({
    required this.serverUrl,
    required this.database,
    required this.username,
    required this.password,
  });

  final String serverUrl;
  final String database;
  final String username;
  final String password;
}

/// Company entry returned by `/api/sales/login`, `/api/sales/profile`, and `/api/sales/companies`.
class AllowedCompany {
  const AllowedCompany({
    required this.id,
    required this.name,
    required this.currencyId,
    required this.currencySymbol,
    required this.isCurrent,
  });

  factory AllowedCompany.fromJson(Map<String, dynamic> json) {
    return AllowedCompany(
      id: ApiJson.asInt(json['id']),
      name: ApiJson.asString(json['name']),
      currencyId: ApiJson.asInt(json['currency_id']),
      currencySymbol: ApiJson.asString(json['currency_symbol'], fallback: '₹'),
      isCurrent: ApiJson.asBool(json['is_current']),
    );
  }

  final int id;
  final String name;
  final int currencyId;
  final String currencySymbol;
  final bool isCurrent;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'currency_id': currencyId,
        'currency_symbol': currencySymbol,
        'is_current': isCurrent,
      };
}

/// Authenticated user session returned after a successful `/api/sales/login`.
class AuthSession {
  const AuthSession({
    required this.serverUrl,
    required this.database,
    required this.username,
    required this.displayName,
    required this.email,
    required this.phone,
    required this.sessionToken,
    required this.userId,
    required this.partnerId,
    required this.companyId,
    required this.companyName,
    required this.currencySymbol,
    required this.isManager,
    required this.isAdmin,
    this.allowedCompanies = const <AllowedCompany>[],
  });

  factory AuthSession.fromLoginResponse({
    required String serverUrl,
    required String requestedDatabase,
    required Map<String, dynamic> data,
  }) {
    final Map<String, dynamic> userMap = ApiJson.asMap(data['user']);
    final Map<String, dynamic> partnerMap = ApiJson.asMap(data['partner']);

    final List<AllowedCompany> companies = ApiJson.asList(
      data['allowed_companies'],
    )
        .map((dynamic e) => AllowedCompany.fromJson(ApiJson.asMap(e)))
        .where((AllowedCompany c) => c.id > 0)
        .toList();

    final String loginValue = ApiJson.asString(
      data['login'],
      fallback: ApiJson.asString(userMap['login']),
    );
    final String nameValue = ApiJson.asString(
      data['name'],
      fallback: ApiJson.asString(userMap['name'], fallback: loginValue),
    );
    final String emailValue = ApiJson.asString(
      data['email'],
      fallback: ApiJson.asString(
        userMap['email'],
        fallback: ApiJson.asString(partnerMap['email']),
      ),
    );
    final String phoneValue = ApiJson.asString(
      data['phone'],
      fallback: ApiJson.asString(partnerMap['phone']),
    );
    final String sessionId = ApiJson.asString(
      data['session_id'],
      fallback: ApiJson.asString(
        data['session_token'],
        fallback: ApiJson.asString(data['token']),
      ),
    );

    return AuthSession(
      serverUrl: serverUrl,
      database: ApiJson.asString(data['db'], fallback: requestedDatabase),
      username: loginValue,
      displayName: nameValue,
      email: emailValue,
      phone: phoneValue,
      sessionToken: sessionId,
      userId: ApiJson.asInt(
        data['user_id'],
        fallback: ApiJson.asInt(
          data['uid'],
          fallback: ApiJson.asInt(data['id']),
        ),
      ),
      partnerId: ApiJson.asInt(
        data['partner_id'],
        fallback: ApiJson.asInt(partnerMap['id']),
      ),
      companyId: ApiJson.asInt(data['company_id'], fallback: 1),
      companyName: ApiJson.asString(data['company_name']),
      currencySymbol: ApiJson.asString(data['currency_symbol'], fallback: '₹'),
      isManager: ApiJson.asBool(data['is_manager']),
      isAdmin: ApiJson.asBool(userMap['is_admin']),
      allowedCompanies: companies,
    );
  }

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final List<AllowedCompany> companies = ApiJson.asList(
      json['allowed_companies'],
    )
        .map((dynamic e) => AllowedCompany.fromJson(ApiJson.asMap(e)))
        .where((AllowedCompany c) => c.id > 0)
        .toList();

    return AuthSession(
      serverUrl: ApiJson.asString(json['server_url']),
      database: ApiJson.asString(json['database']),
      username: ApiJson.asString(json['username']),
      displayName: ApiJson.asString(json['display_name']),
      email: ApiJson.asString(json['email']),
      phone: ApiJson.asString(json['phone']),
      sessionToken: ApiJson.asString(json['session_token']),
      userId: ApiJson.asInt(json['user_id']),
      partnerId: ApiJson.asInt(json['partner_id']),
      companyId: ApiJson.asInt(json['company_id'], fallback: 1),
      companyName: ApiJson.asString(json['company_name']),
      currencySymbol: ApiJson.asString(json['currency_symbol'], fallback: '₹'),
      isManager: ApiJson.asBool(json['is_manager']),
      isAdmin: ApiJson.asBool(json['is_admin']),
      allowedCompanies: companies,
    );
  }

  final String serverUrl;
  final String database;
  final String username;
  final String displayName;
  final String email;
  final String phone;
  final String sessionToken;
  final int userId;
  final int partnerId;
  final int companyId;
  final String companyName;
  final String currencySymbol;
  final bool isManager;
  final bool isAdmin;
  final List<AllowedCompany> allowedCompanies;

  AuthSession copyWith({
    String? serverUrl,
    String? database,
    String? username,
    String? displayName,
    String? email,
    String? phone,
    String? sessionToken,
    int? userId,
    int? partnerId,
    int? companyId,
    String? companyName,
    String? currencySymbol,
    bool? isManager,
    bool? isAdmin,
    List<AllowedCompany>? allowedCompanies,
  }) {
    return AuthSession(
      serverUrl: serverUrl ?? this.serverUrl,
      database: database ?? this.database,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      sessionToken: sessionToken ?? this.sessionToken,
      userId: userId ?? this.userId,
      partnerId: partnerId ?? this.partnerId,
      companyId: companyId ?? this.companyId,
      companyName: companyName ?? this.companyName,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      isManager: isManager ?? this.isManager,
      isAdmin: isAdmin ?? this.isAdmin,
      allowedCompanies: allowedCompanies ?? this.allowedCompanies,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'server_url': serverUrl,
        'database': database,
        'username': username,
        'display_name': displayName,
        'email': email,
        'phone': phone,
        'session_token': sessionToken,
        'user_id': userId,
        'partner_id': partnerId,
        'company_id': companyId,
        'company_name': companyName,
        'currency_symbol': currencySymbol,
        'is_manager': isManager,
        'is_admin': isAdmin,
        'allowed_companies':
            allowedCompanies.map((AllowedCompany c) => c.toJson()).toList(),
      };
}

/// Domain exception raised when authentication fails with a user-facing message.
class AuthException implements Exception {
  const AuthException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}
