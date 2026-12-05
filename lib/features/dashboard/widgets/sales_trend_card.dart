import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

/// Static Sales Trend line chart card with 1W, 1M, 3M, and 1Y views.
class SalesTrendCard extends StatefulWidget {
  const SalesTrendCard({super.key});

  @override
  State<SalesTrendCard> createState() => _SalesTrendCardState();
}

class _SalesTrendCardState extends State<SalesTrendCard> {
  static const Color _darkText = Color(0xFF1C252E);
  static const Color _mutedText = Color(0xFF66737D);
  static const Color _primary = Color(0xFFC68A4D);
  static const Color _gridLine = Color(0xFFF0EFEA);
  static const Color _pillBg = Color(0xFFF5F4EF);

  static const List<String> _ranges = <String>['1W', '1M', '3M'];

  static const Map<String, _SalesRangeConfig> _rangeConfigs =
      <String, _SalesRangeConfig>{
    '1W': _SalesRangeConfig(
      labels: <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
      spots: <FlSpot>[
        FlSpot(0, 22),
        FlSpot(1, 34),
        FlSpot(2, 29),
        FlSpot(3, 46),
        FlSpot(4, 52),
        FlSpot(5, 49),
        FlSpot(6, 60),
      ],
      maxY: 75,
      yInterval: 25,
      xLabelInterval: 1,
      highlightIndex: 4,
      highlightTooltip: '₹52,000',
    ),
    '1M': _SalesRangeConfig(
      labels: <String>['W1', 'W2', 'W3', 'W4', 'W5'],
      spots: <FlSpot>[
        FlSpot(0, 85),
        FlSpot(1, 120),
        FlSpot(2, 105),
        FlSpot(3, 148),
        FlSpot(4, 132),
      ],
      maxY: 180,
      yInterval: 60,
      xLabelInterval: 1,
      highlightIndex: 3,
      highlightTooltip: '₹1,48,000',
    ),
    '3M': _SalesRangeConfig(
      labels: <String>['Oct', 'Nov', 'Dec'],
      spots: <FlSpot>[
        FlSpot(0, 260),
        FlSpot(1, 390),
        FlSpot(2, 340),
      ],
      maxY: 450,
      yInterval: 150,
      xLabelInterval: 1,
      highlightIndex: 1,
      highlightTooltip: '₹3,90,000',
    ),
  };

  static const String _defaultRange = '1W';
  String _selectedRange = _defaultRange;

  @override
  Widget build(BuildContext context) {
    final String activeRange =
        _rangeConfigs.containsKey(_selectedRange) ? _selectedRange : _defaultRange;
    final _SalesRangeConfig config = _rangeConfigs[activeRange]!;

    final lineBarData = LineChartBarData(
      spots: config.spots,
      isCurved: true,
      curveSmoothness: 0.35,
      color: _primary,
      barWidth: 2,
      isStrokeCapRound: true,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
          radius: config.spots.length > 8 ? 3.5 : 4.5,
          color: _primary,
          strokeWidth: 2,
          strokeColor: Colors.white,
        ),
      ),
      belowBarData: BarAreaData(
        show: true,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _primary.withValues(alpha: 0.22),
            _primary.withValues(alpha: 0.01),
          ],
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF0ECE6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bar_chart_rounded,
                color: _primary,
                size: 20,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Sales Trend',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _darkText,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: _pillBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: _ranges.map((range) {
                    final bool isSelected = range == activeRange;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedRange = range),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? _primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          range,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : _darkText,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 165,
            child: Padding(
              padding: const EdgeInsets.only(right: 10),
              child: LineChart(
              LineChartData(
                minX: 0,
                maxX: (config.labels.length - 1).toDouble(),
                minY: 0,
                maxY: config.maxY,
                clipData: const FlClipData.none(),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: true,
                  horizontalInterval: config.yInterval,
                  verticalInterval: 1,
                  getDrawingHorizontalLine: (_) => const FlLine(
                    color: _gridLine,
                    strokeWidth: 1,
                  ),
                  getDrawingVerticalLine: (_) => const FlLine(
                    color: _gridLine,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: const Border(
                    left: BorderSide(color: _gridLine),
                    bottom: BorderSide(color: _gridLine),
                    top: BorderSide(color: _gridLine),
                    right: BorderSide(color: _gridLine),
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 34,
                      interval: config.yInterval,
                      getTitlesWidget: (value, meta) {
                        final int intVal = value.toInt();
                        final String label = intVal == 0 ? '0' : '${intVal}k';
                        return SideTitleWidget(
                          meta: meta,
                          space: 6,
                          child: Text(
                            label,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: _mutedText,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      interval: config.xLabelInterval,
                      getTitlesWidget: (value, meta) {
                        final int idx = value.toInt();
                        if (idx < 0 || idx >= config.labels.length) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          space: 6,
                          child: Text(
                            config.labels[idx],
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: _mutedText,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                showingTooltipIndicators: [
                  ShowingTooltipIndicators([
                    LineBarSpot(
                      lineBarData,
                      0,
                      config.spots[config.highlightIndex],
                    ),
                  ]),
                ],
                lineTouchData: LineTouchData(
                  enabled: false,
                  touchTooltipData: LineTouchTooltipData(
                    tooltipPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    tooltipMargin: 10,
                    tooltipBorderRadius: BorderRadius.circular(14),
                    getTooltipColor: (_) => Colors.white,
                    tooltipBorder: const BorderSide(color: Color(0xFFEDE9E2)),
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        return LineTooltipItem(
                          config.highlightTooltip,
                          const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _darkText,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
                lineBarsData: <LineChartBarData>[lineBarData],
              ),
            ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SalesRangeConfig {
  const _SalesRangeConfig({
    required this.labels,
    required this.spots,
    required this.maxY,
    required this.yInterval,
    required this.xLabelInterval,
    required this.highlightIndex,
    required this.highlightTooltip,
  });

  final List<String> labels;
  final List<FlSpot> spots;
  final double maxY;
  final double yInterval;
  final double xLabelInterval;
  final int highlightIndex;
  final String highlightTooltip;
}
