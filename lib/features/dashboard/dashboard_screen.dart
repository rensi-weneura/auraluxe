import 'package:material_ui/material_ui.dart';

import 'widgets/dashboard_header.dart';
import 'widgets/recent_orders_list.dart';
import 'widgets/summary_cards.dart';

/// Main dashboard screen displaying business overview and KPIs.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static const Color _backgroundColor = Color(0xFFF5F7F8);

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DashboardHeader(),
              SizedBox(height: 20),
              SummaryCards(),
              SizedBox(height: 20),
              RecentOrdersList(),
            ],
          ),
        ),
      ),
    );
  }
}
