// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/models/auth_models.dart';
import '../../features/dashboard/data/dashboard_repository.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/products/data/products_repository.dart';
import '../../features/products/products_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/sales_orders/data/sales_order_repository.dart';
import '../../features/sales_orders/sales_orders_screen.dart';
import '../network/api_client.dart';
import '../storage/secure_storage_service.dart';
import 'app_bottom_bar.dart';

/// Main application shell managing bottom navigation tabs and shared session.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const Color _teal = Color(0xFFC68A4D);

  late final ApiClient _apiClient;
  late final SecureStorageService _storageService;
  late final AuthRepository _authRepository;
  late final DashboardRepository _dashboardRepository;
  late final OdooSalesOrderRepository _salesOrderRepository;
  late final ProductsRepository _productsRepository;

  int _currentIndex = 0;
  AuthSession? _session;
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    _apiClient = ApiClient();
    _storageService = SecureStorageService();
    _authRepository = AuthRepository(
      apiClient: _apiClient,
      storageService: _storageService,
    );
    _dashboardRepository = DashboardRepository(
      apiClient: _apiClient,
      storageService: _storageService,
    );
    _salesOrderRepository = OdooSalesOrderRepository(apiClient: _apiClient);
    _productsRepository = ProductsRepository(
      apiClient: _apiClient,
      storageService: _storageService,
    );

    _restoreSession();
  }

  @override
  void dispose() {
    _apiClient.dispose();
    super.dispose();
  }

  Future<void> _restoreSession() async {
    final stored = await _storageService.readSession();
    if (stored != null && stored.sessionToken.isNotEmpty) {
      _apiClient.setAuthContext(
        ApiAuthContext(
          baseUrl: stored.serverUrl,
          sessionId: stored.sessionToken,
          database: stored.database,
          companyId: stored.companyId,
          userId: stored.userId,
          userName: stored.displayName,
        ),
      );
    }
    if (!mounted) return;
    setState(() {
      _session = stored;
      _isInitializing = false;
    });
  }

  Future<void> _handleLogout() async {
    await _authRepository.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (routeContext) => LoginScreen(
          onLoginSuccess: (_) {
            Navigator.of(routeContext).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => const MainShell(),
              ),
            );
          },
        ),
      ),
      (_) => false,
    );
  }

  bool get _showDashboard => _session?.isAdmin ?? false;

  @override
  Widget build(BuildContext context) {
    if (_isInitializing) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F7F8),
        body: Center(
          child: CircularProgressIndicator(color: _teal),
        ),
      );
    }

    final List<Widget> screens = <Widget>[
      if (_showDashboard)
        DashboardScreen(
          repository: _dashboardRepository,
          onViewAllOrders: () => setState(() => _currentIndex = 1),
          onLogout: _handleLogout,
        ),
      SalesOrdersScreen(
        repository: _salesOrderRepository,
        currencySymbol: _session?.currencySymbol ?? '₹',
        currentUserId: _session?.userId,
        currentUserName: _session?.displayName,
        isAdmin: _showDashboard,
        onLogout: _handleLogout,
      ),
      ProductsScreen(
        repository: _productsRepository,
        isAdmin: _showDashboard,
        onLogout: _handleLogout,
      ),
      ProfileScreen(
        session: _session,
        authService: _authRepository,
        onSessionUpdated: (updated) {
          setState(() => _session = updated);
        },
        onLogout: _handleLogout,
      ),
    ];

    final int safeIndex = _currentIndex.clamp(0, screens.length - 1);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      body: IndexedStack(
        index: safeIndex,
        children: screens,
      ),
      bottomNavigationBar: AppBottomBar(
        currentIndex: safeIndex,
        showDashboard: _showDashboard,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}
