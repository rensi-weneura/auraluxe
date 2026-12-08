import 'package:material_ui/material_ui.dart';

import '../../core/network/api_exceptions.dart';
import 'data/dashboard_repository.dart';
import 'models/dashboard_models.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/recent_orders_list.dart';
import 'widgets/sales_trend_card.dart';
import 'widgets/summary_cards.dart';

/// Main dashboard screen displaying live business overview and KPIs.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.repository,
    this.onViewAllOrders,
    this.onLogout,
  });

  final DashboardRepository? repository;
  final VoidCallback? onViewAllOrders;
  final VoidCallback? onLogout;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const Color _backgroundColor = Color(0xFFFAF8F5);
  static const Color _teal = Color(0xFFC68A4D);
  static const Color _darkText = Color(0xFF202B36);
  static const Color _mutedText = Color(0xFF5D6B78);

  late final DashboardRepository _repository;

  DashboardData? _data;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? DashboardRepository();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    if (_data == null) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final result = await _repository.fetchDashboard();
      if (!mounted) return;
      setState(() {
        _data = result;
        _isLoading = false;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load dashboard data. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/dashboard_bg.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(child: _buildBody()),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _data == null) {
      return const Center(child: CircularProgressIndicator(color: _teal));
    }

    if (_errorMessage != null && _data == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded, size: 48, color: _mutedText),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: _darkText,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadDashboard,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final data = _data!;
    return BackdropGroup(
      child: RefreshIndicator(
        color: _teal,
        onRefresh: _loadDashboard,
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final bool isWide = constraints.maxWidth >= 860;
                    final Widget trendCard = SalesTrendCard(
                      salesTrend: data.salesTrend,
                      currencySymbol: data.currencySymbol,
                    );
                    final Widget recentOrders = RecentOrdersList(
                      orders: data.recentOrders,
                      currencySymbol: data.currencySymbol,
                      onViewAll: widget.onViewAllOrders,
                    );

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DashboardHeader(
                          userName: _repository.activeUserName,
                          companyName: data.companyName,
                          onRefresh: _loadDashboard,
                          onLogout: widget.onLogout,
                        ),
                        const SizedBox(height: 20),
                        SummaryCards(data: data),
                        const SizedBox(height: 16),
                        if (isWide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 3, child: trendCard),
                              const SizedBox(width: 20),
                              Expanded(flex: 2, child: recentOrders),
                            ],
                          )
                        else ...[
                          trendCard,
                          const SizedBox(height: 20),
                          recentOrders,
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
