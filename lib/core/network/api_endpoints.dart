/// Centralized configuration and endpoint paths for the Odoo 19 Sales REST API.
class ApiEndpoints {
  ApiEndpoints._();

  static const String defaultBaseUrl =
      'https://bonehead-onboard-washer.ngrok-free.dev';
  static const String defaultDatabase = 'aura_erp';

  // Authentication & Profile
  static const String login = '/api/sales/login';
  static const String logout = '/api/sales/logout';
  static const String profile = '/api/sales/profile';
  static const String switchCompany = '/api/sales/switch_company';

  // Dashboard
  static const String dashboard = '/api/sales/dashboard';

  // Sales Orders
  static const String orders = '/api/sales/orders/all';
  static const String createOrder = '/api/sales/orders';
  static String orderDetail(int orderId) => '/api/sales/orders/$orderId';
  static String orderUpdate(int orderId) => '/api/sales/orders/$orderId/update';
  static String orderCancel(int orderId) => '/api/sales/orders/$orderId/cancel';
  static String orderDraft(int orderId) => '/api/sales/orders/$orderId/draft';
  static String orderDelete(int orderId) => '/api/sales/orders/$orderId/delete';

  // Order Lines
  static String orderAddLine(int orderId) => '/api/sales/orders/$orderId/lines';
  static String orderLineUpdate(int lineId) =>
      '/api/sales/order_lines/$lineId/update';
  static String orderLineDelete(int lineId) =>
      '/api/sales/order_lines/$lineId/delete';

  // Customers
  static const String customers = '/api/sales/customers';
  static String customerDetail(int partnerId) =>
      '/api/sales/customers/$partnerId';
  static String customerUpdate(int partnerId) =>
      '/api/sales/customers/$partnerId/update';
  static String customerDelete(int partnerId) =>
      '/api/sales/customers/$partnerId/delete';

  // Products
  static const String products = '/api/sales/products';
  static String productDetail(int productId) =>
      '/api/sales/products/$productId';
  static String productDisplay(int productId) =>
      '/api/sales/products/$productId/display';
  static String productUpdate(int productId) =>
      '/api/sales/products/$productId/update';
  static String productDelete(int productId) =>
      '/api/sales/products/$productId/delete';
  static const String productTypes = '/api/sales/product_types';
  static const String productCategories = '/api/sales/product_categories';

  // Lookups
  static const String uoms = '/api/sales/uoms';
  static const String taxes = '/api/sales/taxes';
  static const String paymentTerms = '/api/sales/payment_terms';
  static const String pricelists = '/api/sales/pricelists';
  static const String salespersons = '/api/sales/salespersons';
  static const String companies = '/api/sales/companies';
  static const String currencies = '/api/sales/currencies';

  static String normalizeBaseUrl(String rawUrl) {
    String trimmed = rawUrl.trim();
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }
}
