import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_exceptions.dart';
import '../models/lookup_models.dart';
import '../models/sales_order_models.dart';
import '../theme/sales_order_theme.dart';
import 'lookups_repository.dart';

/// Paginated sales order list payload returned by `GET /api/sales/orders`.
class SalesOrdersPage {
  const SalesOrdersPage({
    required this.orders,
    required this.totalCount,
    required this.page,
    required this.totalPages,
  });

  final List<SalesOrder> orders;
  final int totalCount;
  final int page;
  final int totalPages;
}

/// Contract for fetching and persisting sales orders, customers, products, and lookups.
abstract class SalesOrderRepository {
  int? get currentUserId => null;

  String? get currentUserName => null;

  Future<SalespersonOption?> fetchCurrentSalesperson() async => null;

  Future<SalesLookupsBundle> fetchLookups({bool forceRefresh = false});

  Future<List<Customer>> fetchCustomers({
    String search = '',
    int page = 1,
    int limit = 50,
  });

  Future<Customer> fetchCustomerDetail(int partnerId);

  Future<Customer> createCustomer({
    required String name,
    String email = '',
    String phone = '',
    String company = '',
  });

  Future<List<Product>> fetchProducts({
    String search = '',
    int page = 1,
    int limit = 100,
  });

  Future<Product> fetchProductDetail(int productId);

  Future<SalesOrdersPage> fetchOrders({
    String search = '',
    SalesOrderFilter filter = SalesOrderFilter.all,
    int? createdByUserId,
    int page = 1,
    int limit = 20,
  });

  Future<SalesOrder> fetchOrderDetail(int orderId);

  Future<SalesOrder> createOrder({
    required Customer customer,
    required DateTime orderDate,
    required List<SalesOrderLine> lines,
    int? paymentTermId,
    int? pricelistId,
    int? userId,
    String notes = '',
  });

  Future<SalesOrder> updateOrder(SalesOrder updatedOrder);

  Future<SalesOrder> cancelOrder(int orderId);

  Future<SalesOrder> resetToDraft(int orderId);

  Future<void> deleteOrder(int orderId);
}

/// Real Odoo 19 Sales REST API repository for orders, customers, products, and lookups.
class OdooSalesOrderRepository implements SalesOrderRepository {
  OdooSalesOrderRepository({
    required ApiClient apiClient,
    LookupsRepository? lookupsRepository,
  })  : _apiClient = apiClient,
        _lookupsRepository =
            lookupsRepository ?? LookupsRepository(apiClient: apiClient);

  final ApiClient _apiClient;
  final LookupsRepository _lookupsRepository;

  @override
  int? get currentUserId => _apiClient.authContext?.userId;

  @override
  String? get currentUserName => _apiClient.authContext?.userName;

  @override
  Future<SalespersonOption?> fetchCurrentSalesperson() async {
    final ApiAuthContext? ctx = _apiClient.authContext;
    if (ctx == null) {
      return null;
    }
    if (ctx.userId != null &&
        ctx.userId! > 0 &&
        (ctx.userName?.trim().isNotEmpty ?? false)) {
      return SalespersonOption(
        id: ctx.userId!,
        name: ctx.userName!.trim(),
      );
    }

    final dynamic data = await _apiClient.get(ApiEndpoints.profile);
    final Map<String, dynamic> map = ApiJson.asMap(data);
    final int id = ApiJson.asInt(
      map['id'],
      fallback: ApiJson.asInt(map['user_id']),
    );
    if (id <= 0) {
      return null;
    }
    final String name = ApiJson.asString(
      map['name'],
      fallback: ApiJson.asString(map['login']),
    );
    return SalespersonOption(
      id: id,
      name: name,
      email: ApiJson.asString(map['email']),
    );
  }

  @override
  Future<SalesLookupsBundle> fetchLookups({bool forceRefresh = false}) {
    return _lookupsRepository.fetchAllLookups(forceRefresh: forceRefresh);
  }

  @override
  Future<List<Customer>> fetchCustomers({
    String search = '',
    int page = 1,
    int limit = 50,
  }) async {
    final Map<String, String> query = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
      if (search.trim().isNotEmpty) 'search': search.trim(),
    };
    final dynamic data = await _apiClient.get(
      ApiEndpoints.customers,
      queryParameters: query,
    );
    final Map<String, dynamic> map = ApiJson.asMap(data);
    return ApiJson.asList(map['customers'])
        .map((dynamic item) => Customer.fromJson(ApiJson.asMap(item)))
        .where((Customer c) => c.id > 0)
        .toList();
  }

  @override
  Future<Customer> fetchCustomerDetail(int partnerId) async {
    final dynamic data = await _apiClient.get(
      ApiEndpoints.customerDetail(partnerId),
    );
    return Customer.fromJson(ApiJson.asMap(data));
  }

  @override
  Future<Customer> createCustomer({
    required String name,
    String email = '',
    String phone = '',
    String company = '',
  }) async {
    final int? companyId = _apiClient.authContext?.companyId;
    final dynamic data = await _apiClient.post(
      ApiEndpoints.customers,
      body: <String, dynamic>{
        'name': name.trim(),
        'is_company': company.trim().isNotEmpty,
        if (email.trim().isNotEmpty) 'email': email.trim(),
        if (phone.trim().isNotEmpty) 'phone': phone.trim(),
        if (company.trim().isNotEmpty) 'comment': 'Company: ${company.trim()}',
        if (companyId != null && companyId > 0) 'company_id': companyId,
        'customer_rank': 1,
      },
    );
    return Customer.fromJson(ApiJson.asMap(data));
  }

  @override
  Future<List<Product>> fetchProducts({
    String search = '',
    int page = 1,
    int limit = 100,
  }) async {
    final Map<String, String> query = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
      if (search.trim().isNotEmpty) 'search': search.trim(),
    };
    final dynamic data = await _apiClient.get(
      ApiEndpoints.products,
      queryParameters: query,
    );
    final Map<String, dynamic> map = ApiJson.asMap(data);
    return ApiJson.asList(map['products'])
        .map((dynamic item) => Product.fromJson(ApiJson.asMap(item)))
        .where((Product p) => p.id > 0)
        .toList();
  }

  @override
  Future<Product> fetchProductDetail(int productId) async {
    final dynamic data = await _apiClient.get(
      ApiEndpoints.productDetail(productId),
    );
    return Product.fromJson(ApiJson.asMap(data));
  }

  @override
  Future<SalesOrdersPage> fetchOrders({
    String search = '',
    SalesOrderFilter filter = SalesOrderFilter.all,
    int? createdByUserId,
    int page = 1,
    int limit = 20,
  }) async {
    final Map<String, String> query = <String, String>{
      'state': filter.apiStateParam,
      'page': page.toString(),
      'limit': limit.toString(),
      if (search.trim().isNotEmpty) 'search': search.trim(),
      if (createdByUserId != null && createdByUserId > 0)
        'user_id': createdByUserId.toString(),
    };
    final dynamic data = await _apiClient.get(
      ApiEndpoints.orders,
      queryParameters: query,
    );
    final Map<String, dynamic> map = ApiJson.asMap(data);
    final List<SalesOrder> orders = ApiJson.asList(map['orders'])
        .map((dynamic item) => SalesOrder.fromJson(ApiJson.asMap(item)))
        .where((SalesOrder o) => o.id > 0)
        .toList();

    return SalesOrdersPage(
      orders: orders,
      totalCount: ApiJson.asInt(map['total_count'], fallback: orders.length),
      page: ApiJson.asInt(map['page'], fallback: page),
      totalPages: ApiJson.asInt(map['total_pages'], fallback: 1),
    );
  }

  @override
  Future<SalesOrder> fetchOrderDetail(int orderId) async {
    final dynamic data = await _apiClient.get(
      ApiEndpoints.orderDetail(orderId),
    );
    return SalesOrder.fromJson(ApiJson.asMap(data));
  }

  @override
  Future<SalesOrder> createOrder({
    required Customer customer,
    required DateTime orderDate,
    required List<SalesOrderLine> lines,
    int? paymentTermId,
    int? pricelistId,
    int? userId,
    String notes = '',
  }) async {
    final int? companyId = _apiClient.authContext?.companyId;
    int? effectiveUserId =
        (userId != null && userId > 0) ? userId : _apiClient.authContext?.userId;
    if (effectiveUserId == null || effectiveUserId <= 0) {
      try {
        final SalespersonOption? salesperson = await fetchCurrentSalesperson();
        if (salesperson != null && salesperson.id > 0) {
          effectiveUserId = salesperson.id;
        }
      } catch (_) {
        // Let backend assign default salesperson if profile lookup is unavailable.
      }
    }

    final dynamic data = await _apiClient.post(
      ApiEndpoints.createOrder,
      body: <String, dynamic>{
        'partner_id': customer.id,
        'date_order': SalesOrderFormatters.formatOdooDateTime(orderDate),
        if (companyId != null && companyId > 0) 'company_id': companyId,
        if (paymentTermId != null && paymentTermId > 0)
          'payment_term_id': paymentTermId,
        if (pricelistId != null && pricelistId > 0) 'pricelist_id': pricelistId,
        if (effectiveUserId != null && effectiveUserId > 0)
          'user_id': effectiveUserId,
        if (notes.trim().isNotEmpty) 'note': notes.trim(),
        'order_lines': lines
            .map((SalesOrderLine line) => line.toApiPayload(includeLineId: false))
            .toList(),
      },
    );

    return SalesOrder.fromJson(ApiJson.asMap(data));
  }

  @override
  Future<SalesOrder> updateOrder(SalesOrder updatedOrder) async {
    final dynamic data = await _apiClient.put(
      ApiEndpoints.orderUpdate(updatedOrder.id),
      body: <String, dynamic>{
        'partner_id': updatedOrder.customer.id,
        'date_order': SalesOrderFormatters.formatOdooDateTime(
          updatedOrder.orderDate,
        ),
        if (updatedOrder.paymentTermId != null &&
            updatedOrder.paymentTermId! > 0)
          'payment_term_id': updatedOrder.paymentTermId,
        if (updatedOrder.pricelistId != null && updatedOrder.pricelistId! > 0)
          'pricelist_id': updatedOrder.pricelistId,
        if (updatedOrder.userId != null && updatedOrder.userId! > 0)
          'user_id': updatedOrder.userId,
        'note': updatedOrder.notes.trim(),
        'order_lines': updatedOrder.lines
            .map((SalesOrderLine line) => line.toApiPayload(includeLineId: true))
            .toList(),
      },
    );
    return SalesOrder.fromJson(ApiJson.asMap(data));
  }

  @override
  Future<SalesOrder> cancelOrder(int orderId) async {
    final dynamic data = await _apiClient.post(
      ApiEndpoints.orderCancel(orderId),
    );
    return SalesOrder.fromJson(ApiJson.asMap(data));
  }

  @override
  Future<SalesOrder> resetToDraft(int orderId) async {
    final dynamic data = await _apiClient.post(
      ApiEndpoints.orderDraft(orderId),
    );
    return SalesOrder.fromJson(ApiJson.asMap(data));
  }

  @override
  Future<void> deleteOrder(int orderId) async {
    await _apiClient.delete(ApiEndpoints.orderDelete(orderId));
  }
}
