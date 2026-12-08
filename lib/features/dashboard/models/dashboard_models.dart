/// Models for the `GET /api/sales/dashboard` response.
class DashboardData {
  const DashboardData({
    required this.quotationsCount,
    required this.quotationsAmount,
    required this.salesOrdersCount,
    required this.salesOrdersAmount,
    required this.toInvoiceCount,
    required this.winRate,
    required this.overdueActivitiesCount,
    required this.totalProductsCount,
    required this.currencySymbol,
    required this.companyName,
    required this.recentOrders,
    required this.topProducts,
    required this.salesTrend,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      quotationsCount: _parseInt(json['quotations_count']),
      quotationsAmount: _parseDouble(json['quotations_amount']),
      salesOrdersCount: _parseInt(json['sales_orders_count']),
      salesOrdersAmount: _parseDouble(json['sales_orders_amount']),
      toInvoiceCount: _parseInt(json['to_invoice_count']),
      winRate: _parseDouble(json['win_rate']),
      overdueActivitiesCount: _parseInt(json['overdue_activities_count']),
      totalProductsCount: _parseInt(json['total_products_count']),
      currencySymbol: _parseString(json['currency_symbol'], fallback: '₹'),
      companyName: _parseString(json['company_name']),
      recentOrders: _parseList(json['recent_orders'])
          .map(DashboardRecentOrder.fromJson)
          .toList(),
      topProducts: _parseList(json['top_products'])
          .map(DashboardTopProduct.fromJson)
          .toList(),
      salesTrend: _parseSalesTrend(json['sales_trend']),
    );
  }

  final int quotationsCount;
  final double quotationsAmount;
  final int salesOrdersCount;
  final double salesOrdersAmount;
  final int toInvoiceCount;
  final double winRate;
  final int overdueActivitiesCount;
  final int totalProductsCount;
  final String currencySymbol;
  final String companyName;
  final List<DashboardRecentOrder> recentOrders;
  final List<DashboardTopProduct> topProducts;
  final Map<String, List<SalesTrendPoint>> salesTrend;
}

/// Recent order item returned inside [DashboardData.recentOrders].
class DashboardRecentOrder {
  const DashboardRecentOrder({
    required this.id,
    required this.name,
    required this.partnerName,
    required this.amountTotal,
    required this.state,
    required this.dateOrder,
  });

  factory DashboardRecentOrder.fromJson(Map<String, dynamic> json) {
    return DashboardRecentOrder(
      id: _parseInt(json['id']),
      name: _parseString(json['name']),
      partnerName: _parseString(json['partner_name']),
      amountTotal: _parseDouble(json['amount_total']),
      state: _parseString(json['state']),
      dateOrder: _parseString(json['date_order']),
    );
  }

  final int id;
  final String name;
  final String partnerName;
  final double amountTotal;
  final String state;
  final String dateOrder;
}

/// Top selling product item returned inside [DashboardData.topProducts].
class DashboardTopProduct {
  const DashboardTopProduct({
    required this.productId,
    required this.productName,
    required this.qtySold,
    required this.totalRevenue,
  });

  factory DashboardTopProduct.fromJson(Map<String, dynamic> json) {
    return DashboardTopProduct(
      productId: _parseInt(json['product_id']),
      productName: _parseString(json['product_name']),
      qtySold: _parseDouble(json['qty_sold']),
      totalRevenue: _parseDouble(json['total_revenue']),
    );
  }

  final int productId;
  final String productName;
  final double qtySold;
  final double totalRevenue;
}

/// Single time-series data point returned inside [DashboardData.salesTrend].
class SalesTrendPoint {
  const SalesTrendPoint({
    required this.label,
    required this.date,
    required this.amount,
    required this.count,
  });

  factory SalesTrendPoint.fromJson(Map<String, dynamic> json) {
    return SalesTrendPoint(
      label: _parseString(json['label']),
      date: _parseString(json['date']),
      amount: _parseDouble(json['amount']),
      count: _parseInt(json['count']),
    );
  }

  final String label;
  final String date;
  final double amount;
  final int count;
}

int _parseInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? fallback;
  return fallback;
}

double _parseDouble(dynamic value, {double fallback = 0.0}) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim()) ?? fallback;
  return fallback;
}

String _parseString(dynamic value, {String fallback = ''}) {
  if (value == null || value is bool) return fallback;
  final text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

List<Map<String, dynamic>> _parseList(dynamic value) {
  if (value is! List) return const <Map<String, dynamic>>[];
  return value
      .whereType<Map<dynamic, dynamic>>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList();
}

Map<String, List<SalesTrendPoint>> _parseSalesTrend(dynamic value) {
  if (value is! Map) return const <String, List<SalesTrendPoint>>{};
  final result = <String, List<SalesTrendPoint>>{};
  for (final entry in value.entries) {
    final key = entry.key.toString().trim();
    if (key.isEmpty) continue;
    result[key] = _parseList(entry.value)
        .map(SalesTrendPoint.fromJson)
        .toList();
  }
  return result;
}
