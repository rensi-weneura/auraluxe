import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_exceptions.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../auth/models/auth_models.dart';
import '../models/product_models.dart';

/// Repository for loading live product catalog, categories, and product details.
class ProductsRepository {
  ProductsRepository({
    ApiClient? apiClient,
    SessionStorageService? storageService,
  })  : _apiClient = apiClient ?? ApiClient(),
        _storageService = storageService ?? SecureStorageService();

  final ApiClient _apiClient;
  final SessionStorageService _storageService;

  Future<void> _ensureAuthenticated() async {
    if (_apiClient.authContext != null) {
      return;
    }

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

  Future<ProductListPage> fetchProducts({
    String? search,
    int? categId,
    int page = 1,
    int? limit,
  }) async {
    await _ensureAuthenticated();

    final Map<String, String> query = <String, String>{
      'page': page.toString(),
      'limit': (limit != null && limit > 0) ? limit.toString() : 'all',
    };
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (categId != null && categId > 0) {
      query['categ_id'] = categId.toString();
    }

    final dynamic data = await _apiClient.get(
      ApiEndpoints.products,
      queryParameters: query,
    );
    return ProductListPage.fromJson(ApiJson.asMap(data));
  }

  Future<ProductDetail> fetchProductDetail(int id) async {
    await _ensureAuthenticated();

    final dynamic data = await _apiClient.get(ApiEndpoints.productDetail(id));
    return ProductDetail.fromJson(ApiJson.asMap(data));
  }

  Future<List<ProductCategory>> fetchCategories() async {
    await _ensureAuthenticated();

    final dynamic data = await _apiClient.get(ApiEndpoints.productCategories);
    return ApiJson.asList(data)
        .map((dynamic e) => ProductCategory.fromJson(ApiJson.asMap(e)))
        .where((ProductCategory c) => c.id > 0 && c.name.isNotEmpty)
        .toList();
  }
}
