import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../models/dashboard_models.dart';

/// Sales Trend line chart card driven by [DashboardData.salesTrend].
class SalesTrendCard extends StatefulWidget {
  const SalesTrendCard({
    super.key,
    required this.salesTrend,
    this.currencySymbol = '₹',
  });

  final Map<String, List<SalesTrendPoint>> salesTrend;
  final String currencySymbol;

  @override
  State<SalesTrendCard> createState() => _SalesTrendCardState();
}

class _SalesTrendCardState extends State<SalesTrendCard> {
  static const Color _darkText = Color(0xFF1C252E);
  static const Color _mutedText = Color(0xFF66737D);
  static const Color _primary = Color(0xFFC68A4D);
  static const Color _gridLine = Color(0xFFF0EFEA);
  static const Color _pillBg = Color(0xFFF5F4EF);

  static const List<String> _defaultRanges = <String>['1W', '1M', '3M'];

  String _selectedRange = '1W';
  int? _selectedSpotIndex;

  @override
  Widget build(BuildContext context) {
    final List<String> ranges = widget.salesTrend.isNotEmpty
        ? widget.salesTrend.keys.toList()
        : _defaultRanges;
    final String activeRange =
        ranges.contains(_selectedRange) ? _selectedRange : ranges.first;
    final List<SalesTrendPoint> points =
        widget.salesTrend[activeRange] ?? const <SalesTrendPoint>[];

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
                  children: ranges.map((range) {
                    final bool isSelected = range == activeRange;
                    return GestureDetector(
                      onTap: () => setState(() {
                        _selectedRange = range;
                        _selectedSpotIndex = null;
                      }),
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
            child: points.isEmpty
                ? const Center(
                    child: Text(
                      'No sales trend data available.',
                      style: TextStyle(
                        fontSize: 13,
                        color: _mutedText,
                      ),
                    ),
                  )
                : _buildChart(points),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(List<SalesTrendPoint> points) {
    final List<FlSpot> spots = List<FlSpot>.generate(
      points.length,
      (index) => FlSpot(index.toDouble(), points[index].amount),
    );

    final double maxAmount = points.fold<double>(
      0,
      (prev, point) => point.amount > prev ? point.amount : prev,
    );
    final double yInterval =
        maxAmount <= 0 ? 1000 : _niceStep((maxAmount * 1.2) / 3);
    final double maxY = maxAmount <= 0
        ? 3000
        : ((maxAmount * 1.15) / yInterval).ceil() * yInterval;

    final int highlightIndex = _defaultHighlightIndex(points);
    final int activeSpotIndex =
        (_selectedSpotIndex != null && _selectedSpotIndex! < spots.length)
            ? _selectedSpotIndex!
            : highlightIndex;

    final int labelStep = points.length <= 7
        ? 1
        : (points.length <= 14 ? 3 : (points.length / 5).ceil());

    final lineBarData = LineChartBarData(
      spots: spots,
      isCurved: true,
      curveSmoothness: 0.35,
      preventCurveOverShooting: true,
      color: _primary,
      barWidth: 2,
      isStrokeCapRound: true,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, barData, index) {
          final bool isActive = index == activeSpotIndex;
          final double baseRadius =
              points.length > 15 ? 2.5 : (points.length > 8 ? 3.5 : 4.5);
          return FlDotCirclePainter(
            radius: isActive ? baseRadius + 2 : baseRadius,
            color: _primary,
            strokeWidth: isActive ? 3 : (points.length > 15 ? 1.5 : 2),
            strokeColor: Colors.white,
          );
        },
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

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: points.length > 1 ? (points.length - 1).toDouble() : 1,
          minY: 0,
          maxY: maxY,
          clipData: const FlClipData.none(),
          extraLinesData: ExtraLinesData(
            verticalLines: [
              VerticalLine(
                x: activeSpotIndex.toDouble(),
                color: _primary.withValues(alpha: 0.35),
                strokeWidth: 2,
              ),
            ],
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: true,
            horizontalInterval: yInterval,
            verticalInterval: labelStep.toDouble(),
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
                reservedSize: 38,
                interval: yInterval,
                getTitlesWidget: (value, meta) {
                  return SideTitleWidget(
                    meta: meta,
                    space: 6,
                    child: Text(
                      _formatYAxisLabel(value),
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
                interval: 1,
                getTitlesWidget: (value, meta) {
                  if (value != value.roundToDouble()) {
                    return const SizedBox.shrink();
                  }
                  final int idx = value.toInt();
                  if (idx < 0 || idx >= points.length || idx % labelStep != 0) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    space: 6,
                    child: Text(
                      points[idx].label,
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
                spots[activeSpotIndex],
              ),
            ]),
          ],
          lineTouchData: LineTouchData(
            enabled: true,
            handleBuiltInTouches: false,
            touchSpotThreshold: 40,
            touchCallback: (FlTouchEvent event, LineTouchResponse? response) {
              if (event.isInterestedForInteractions &&
                  response?.lineBarSpots != null &&
                  response!.lineBarSpots!.isNotEmpty) {
                final int touchedIndex = response.lineBarSpots!.first.spotIndex;
                if (touchedIndex != _selectedSpotIndex) {
                  setState(() => _selectedSpotIndex = touchedIndex);
                }
              }
            },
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
                    _formatCurrency(spot.y.round(), widget.currencySymbol),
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
    );
  }

  static int _defaultHighlightIndex(List<SalesTrendPoint> points) {
    int bestIndex = points.length - 1;
    double bestAmount = -1;
    for (int i = 0; i < points.length; i++) {
      if (points[i].amount > bestAmount) {
        bestAmount = points[i].amount;
        bestIndex = i;
      }
    }
    return bestAmount > 0 ? bestIndex : points.length - 1;
  }

  static double _niceStep(double rawStep) {
    if (rawStep <= 0) return 1000;
    final double magnitude =
        math.pow(10, (math.log(rawStep) / math.ln10).floor()).toDouble();
    final double residual = rawStep / magnitude;
    final double niceResidual;
    if (residual <= 1) {
      niceResidual = 1;
    } else if (residual <= 2) {
      niceResidual = 2;
    } else if (residual <= 2.5) {
      niceResidual = 2.5;
    } else if (residual <= 5) {
      niceResidual = 5;
    } else {
      niceResidual = 10;
    }
    return niceResidual * magnitude;
  }

  static String _formatYAxisLabel(double value) {
    if (value == 0) return '0';
    if (value >= 1000) {
      final double k = value / 1000;
      return k == k.roundToDouble()
          ? '${k.toInt()}k'
          : '${k.toStringAsFixed(1)}k';
    }
    return value.toInt().toString();
  }

  static String _formatCurrency(int amount, String currencySymbol) {
    final String digits = amount.toString();
    if (digits.length <= 3) {
      return '$currencySymbol$digits';
    }
    final String lastThree = digits.substring(digits.length - 3);
    final String rest = digits.substring(0, digits.length - 3);
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < rest.length; i++) {
      final int remaining = rest.length - i;
      buffer.write(rest[i]);
      if (remaining > 1 && remaining.isOdd) {
        buffer.write(',');
      }
    }
    return '$currencySymbol$buffer,$lastThree';
  }
}
