/// Summary KPI metrics for the dashboard.
class DashboardSummary {
  const DashboardSummary({
    required this.totalSales,
    required this.totalOrders,
    required this.pendingOrders,
    required this.totalProducts,
  });

  final int totalSales;
  final int totalOrders;
  final int pendingOrders;
  final int totalProducts;
}

/// Single day sales entry for the weekly sales overview.
class WeeklySale {
  const WeeklySale({
    required this.day,
    required this.amount,
  });

  final String day;
  final int amount;
}

/// Recent sales order summary item.
class RecentOrder {
  const RecentOrder({
    required this.orderId,
    required this.customerName,
    required this.amount,
    required this.status,
  });

  final String orderId;
  final String customerName;
  final int amount;
  final String status;
}

/// Dummy data for the dashboard feature.
class DashboardDummyData {
  const DashboardDummyData._();

  static const DashboardSummary summary = DashboardSummary(
    totalSales: 248500,
    totalOrders: 128,
    pendingOrders: 12,
    totalProducts: 86,
  );

  static const List<WeeklySale> weeklySales = [
    WeeklySale(day: 'Mon', amount: 20000),
    WeeklySale(day: 'Tue', amount: 30000),
    WeeklySale(day: 'Wed', amount: 36000),
    WeeklySale(day: 'Thu', amount: 42000),
    WeeklySale(day: 'Fri', amount: 34000),
    WeeklySale(day: 'Sat', amount: 50000),
    WeeklySale(day: 'Sun', amount: 62000),
  ];

  static const List<RecentOrder> recentOrders = [
    RecentOrder(
      orderId: 'SO-0108',
      customerName: 'Priya Shah',
      amount: 8500,
      status: 'Confirmed',
    ),
    RecentOrder(
      orderId: 'SO-0107',
      customerName: 'Neha Joshi',
      amount: 12000,
      status: 'Draft',
    ),
    RecentOrder(
      orderId: 'SO-0106',
      customerName: 'Kavita Desai',
      amount: 4800,
      status: 'Confirmed',
    ),
    RecentOrder(
      orderId: 'SO-0105',
      customerName: 'Ritu Mehta',
      amount: 15200,
      status: 'Draft',
    ),
    RecentOrder(
      orderId: 'SO-0104',
      customerName: 'Amit Patel',
      amount: 9600,
      status: 'Confirmed',
    ),
  ];
}
