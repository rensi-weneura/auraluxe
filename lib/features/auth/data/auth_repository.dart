import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_exceptions.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../models/auth_models.dart';

/// Contract for Aura Luxe authentication & session lifecycle operations.
abstract class AuthService {
  List<String> get availableDatabases;

  Future<AuthSession> login(AuthCredentials credentials);

  Future<AuthSession> fetchProfile();

  Future<AuthSession> switchCompany(int companyId);

  Future<void> logout();

  Future<AuthSession?> restoreValidatedSession();
}

/// Real Odoo 19 REST API authentication repository.
class AuthRepository implements AuthService {
  AuthRepository({
    required this._apiClient,
    required this._storageService,
  });

  final ApiClient _apiClient;
  final SessionStorageService _storageService;

  @override
  List<String> get availableDatabases => const <String>[
        ApiEndpoints.defaultDatabase,
      ];

  void _applySessionToClient(AuthSession session) {
    _apiClient.setAuthContext(
      ApiAuthContext(
        baseUrl: session.serverUrl,
        sessionId: session.sessionToken,
        database: session.database,
        companyId: session.companyId,
        userId: session.userId,
        userName: session.displayName,
      ),
    );
  }

  @override
  Future<AuthSession> login(AuthCredentials credentials) async {
    final String normalizedUrl =
        ApiEndpoints.normalizeBaseUrl(credentials.serverUrl);
    final String database = credentials.database.trim();
    final String username = credentials.username.trim();

    _apiClient.updateBaseUrl(normalizedUrl);
    _apiClient.clearAuthContext();

    try {
      final dynamic data = await _apiClient.post(
        ApiEndpoints.login,
        requireAuth: false,
        overrideDatabase: database,
        queryParameters: <String, String>{
          if (database.isNotEmpty) 'db': database,
        },
        body: <String, dynamic>{
          'login': username,
          'password': credentials.password,
          if (database.isNotEmpty) 'db': database,
        },
      );

      final Map<String, dynamic> payload = ApiJson.asMap(data);
      final AuthSession session = AuthSession.fromLoginResponse(
        serverUrl: normalizedUrl,
        requestedDatabase: database,
        data: payload,
      );

      if (session.sessionToken.isEmpty) {
        throw const AuthException(
          'Authentication succeeded but no session ID was returned by the server.',
          code: 'missing_session',
        );
      }

      _applySessionToClient(session);
      await _storageService.saveSession(session);
      return session;
    } on ApiException catch (error) {
      throw AuthException(
        error.message,
        code: error.statusCode?.toString(),
      );
    }
  }

  @override
  Future<AuthSession> fetchProfile() async {
    final dynamic data = await _apiClient.get(ApiEndpoints.profile);
    final Map<String, dynamic> payload = ApiJson.asMap(data);
    final ApiAuthContext? currentContext = _apiClient.authContext;
    final AuthSession? stored = await _storageService.readSession();

    final List<AllowedCompany> companies = ApiJson.asList(
      payload['allowed_companies'],
    )
        .map((dynamic e) => AllowedCompany.fromJson(ApiJson.asMap(e)))
        .where((AllowedCompany c) => c.id > 0)
        .toList();

    final AuthSession updated = AuthSession(
      serverUrl: currentContext?.baseUrl ??
          stored?.serverUrl ??
          _apiClient.baseUrl,
      database: currentContext?.database ??
          stored?.database ??
          ApiEndpoints.defaultDatabase,
      username: ApiJson.asString(
        payload['login'],
        fallback: stored?.username ?? '',
      ),
      displayName: ApiJson.asString(
        payload['name'],
        fallback: stored?.displayName ?? '',
      ),
      email: ApiJson.asString(
        payload['email'],
        fallback: stored?.email ?? '',
      ),
      phone: ApiJson.asString(
        payload['phone'],
        fallback: stored?.phone ?? '',
      ),
      sessionToken: currentContext?.sessionId ?? stored?.sessionToken ?? '',
      userId: ApiJson.asInt(
        payload['id'],
        fallback: stored?.userId ?? 0,
      ),
      partnerId: ApiJson.asInt(
        payload['partner_id'],
        fallback: stored?.partnerId ?? 0,
      ),
      companyId: ApiJson.asInt(
        payload['company_id'],
        fallback: currentContext?.companyId ?? stored?.companyId ?? 1,
      ),
      companyName: ApiJson.asString(
        payload['company_name'],
        fallback: stored?.companyName ?? '',
      ),
      currencySymbol: ApiJson.asString(
        payload['currency_symbol'],
        fallback: stored?.currencySymbol ?? '₹',
      ),
      isManager: ApiJson.asBool(
        payload['is_manager'],
        fallback: stored?.isManager ?? false,
      ),
      isAdmin: stored?.isAdmin ?? false,
      allowedCompanies:
          companies.isNotEmpty ? companies : (stored?.allowedCompanies ?? const <AllowedCompany>[]),
    );

    _applySessionToClient(updated);
    await _storageService.saveSession(updated);
    return updated;
  }

  @override
  Future<AuthSession> switchCompany(int companyId) async {
    final dynamic data = await _apiClient.post(
      ApiEndpoints.switchCompany,
      body: <String, dynamic>{'company_id': companyId},
    );
    final Map<String, dynamic> payload = ApiJson.asMap(data);
    final AuthSession? current = await _storageService.readSession();
    final int nextCompanyId = ApiJson.asInt(
      payload['company_id'],
      fallback: companyId,
    );
    final String nextCompanyName = ApiJson.asString(payload['company_name']);
    final String nextCurrencySymbol = ApiJson.asString(
      payload['currency_symbol'],
      fallback: current?.currencySymbol ?? '₹',
    );

    if (current != null) {
      final List<AllowedCompany> updatedCompanies = current.allowedCompanies
          .map(
            (AllowedCompany c) => AllowedCompany(
              id: c.id,
              name: c.name,
              currencyId: c.currencyId,
              currencySymbol: c.currencySymbol,
              isCurrent: c.id == nextCompanyId,
            ),
          )
          .toList();

      final AuthSession updated = current.copyWith(
        companyId: nextCompanyId,
        companyName: nextCompanyName,
        currencySymbol: nextCurrencySymbol,
        allowedCompanies: updatedCompanies,
      );
      _applySessionToClient(updated);
      await _storageService.saveSession(updated);
      return updated;
    }

    return fetchProfile();
  }

  @override
  Future<void> logout() async {
    try {
      if (_apiClient.authContext != null) {
        await _apiClient.post(ApiEndpoints.logout);
      }
    } catch (_) {
      // Clear local credentials even if server session already expired.
    } finally {
      _apiClient.clearAuthContext();
      await _storageService.clearSession();
    }
  }

  @override
  Future<AuthSession?> restoreValidatedSession() async {
    final AuthSession? stored = await _storageService.readSession();
    if (stored == null || stored.sessionToken.isEmpty) {
      return null;
    }

    _applySessionToClient(stored);
    try {
      return await fetchProfile();
    } on ApiException catch (error) {
      if (error.isUnauthorized) {
        _apiClient.clearAuthContext();
        await _storageService.clearSession();
        return null;
      }
      // Keep stored session when offline so user isn't unexpectedly wiped on transient network drop,
      // OR wait: if server is unreachable, still let them either retry or fall back to Login.
      // Returning stored when transient network error occurs preserves offline resilience,
      // while 401 clears stored session immediately.
      return stored;
    }
  }
}
