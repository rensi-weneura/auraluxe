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

  Future<DisplayWizardData> fetchDisplayWizard(
    int productId, {
    int? variantId,
    int? locationId,
    int? locationDestId,
    int? pickingTypeId,
  }) async {
    await _ensureAuthenticated();

    final Map<String, String> query = <String, String>{};
    if (variantId != null && variantId > 0) {
      query['variant_id'] = variantId.toString();
    }
    if (locationId != null && locationId > 0) {
      query['location_id'] = locationId.toString();
    }
    if (locationDestId != null && locationDestId > 0) {
      query['location_dest_id'] = locationDestId.toString();
    }
    if (pickingTypeId != null && pickingTypeId > 0) {
      query['picking_type_id'] = pickingTypeId.toString();
    }

    final dynamic data = await _apiClient.get(
      ApiEndpoints.productDisplay(productId),
      queryParameters: query.isEmpty ? null : query,
    );
    return DisplayWizardData.fromJson(ApiJson.asMap(data));
  }

  Future<DisplaySaveResult> deactivateDisplay(int productId) async {
    await _ensureAuthenticated();

    final dynamic data = await _apiClient.post(
      ApiEndpoints.productDisplay(productId),
      body: <String, dynamic>{'is_display': false},
    );
    return DisplaySaveResult.fromJson(ApiJson.asMap(data));
  }

  Future<DisplaySaveResult> transferStockToDisplay({
    required int productId,
    int? variantId,
    int? pickingTypeId,
    int? locationId,
    int? locationDestId,
    double quantity = 1.0,
  }) async {
    await _ensureAuthenticated();

    final Map<String, dynamic> body = <String, dynamic>{
      'quantity': quantity,
    };
    if (variantId != null && variantId > 0) {
      body['product_id'] = variantId;
    }
    if (pickingTypeId != null && pickingTypeId > 0) {
      body['picking_type_id'] = pickingTypeId;
    }
    if (locationId != null && locationId > 0) {
      body['location_id'] = locationId;
    }
    if (locationDestId != null && locationDestId > 0) {
      body['location_dest_id'] = locationDestId;
    }

    final dynamic data = await _apiClient.post(
      ApiEndpoints.productDisplay(productId),
      body: body,
    );
    return DisplaySaveResult.fromJson(ApiJson.asMap(data));
  }

  Future<Product> createProduct({
    required String name,
    required double listPrice,
    required int categId,
    String? barcode,
  }) async {
    await _ensureAuthenticated();

    final Map<String, dynamic> body = <String, dynamic>{
      'name': name.trim(),
      'list_price': listPrice,
      'categ_id': categId,
    };
    final String trimmedBarcode = barcode?.trim() ?? '';
    if (trimmedBarcode.isNotEmpty) {
      body['barcode'] = trimmedBarcode;
    }

    final dynamic data = await _apiClient.post(
      ApiEndpoints.products,
      body: body,
    );
    return Product.fromJson(ApiJson.asMap(data));
  }

  Future<Product> updateProduct({
    required int productId,
    required String name,
    required double listPrice,
    required int categId,
    String? barcode,
  }) async {
    await _ensureAuthenticated();

    final Map<String, dynamic> body = <String, dynamic>{
      'name': name.trim(),
      'list_price': listPrice,
      'categ_id': categId,
      'barcode': barcode?.trim() ?? '',
    };

    final dynamic data = await _apiClient.put(
      ApiEndpoints.productUpdate(productId),
      body: body,
    );
    return Product.fromJson(ApiJson.asMap(data));
  }
}
