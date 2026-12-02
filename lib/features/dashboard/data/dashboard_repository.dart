import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_exceptions.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../auth/models/auth_models.dart';
import '../models/dashboard_models.dart';

/// Repository for loading live dashboard KPIs and recent orders.
class DashboardRepository {
  DashboardRepository({
    ApiClient? apiClient,
    SessionStorageService? storageService,
  })  : _apiClient = apiClient ?? ApiClient(),
        _storageService = storageService ?? SecureStorageService();

  final ApiClient _apiClient;
  final SessionStorageService _storageService;

  String? get activeUserName => _apiClient.authContext?.userName;

  Future<DashboardData> fetchDashboard() async {
    if (_apiClient.authContext == null) {
      final AuthSession? session = await _storageService.readSession();
      if (session == null || session.sessionToken.isEmpty) {
        throw const ApiException(message: 'Please log in again.');
      }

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

    final dynamic data = await _apiClient.get(ApiEndpoints.dashboard);
    return DashboardData.fromJson(ApiJson.asMap(data));
  }
}
