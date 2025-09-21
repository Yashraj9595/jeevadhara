import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class WaterLevelChartWidget extends StatefulWidget {
  final List<Map<String, dynamic>> chartData;
  final Function(String) onTimeRangeChanged;
  final String selectedTimeRange;

  const WaterLevelChartWidget({
    Key? key,
    required this.chartData,
    required this.onTimeRangeChanged,
    required this.selectedTimeRange,
  }) : super(key: key);

  @override
  State<WaterLevelChartWidget> createState() => _WaterLevelChartWidgetState();
}

class _WaterLevelChartWidgetState extends State<WaterLevelChartWidget> {
  bool _isAreaChart = false;
  final List<String> _timeRanges = ['7D', '1M', '3M', '1Y', 'All'];

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDarkMode ? AppTheme.cardDark : AppTheme.cardLight,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppTheme.elevationShadow(1, isLight: !isDarkMode),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Water Level Trends',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  color: isDarkMode
                      ? AppTheme.textPrimaryDark
                      : AppTheme.textPrimaryLight,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _isAreaChart = !_isAreaChart),
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryLight.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppTheme.primaryLight,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CustomIconWidget(
                            iconName:
                                _isAreaChart ? 'show_chart' : 'area_chart',
                            color: AppTheme.primaryLight,
                            size: 16,
                          ),
                          SizedBox(width: 1.w),
                          Text(
                            _isAreaChart ? 'Line' : 'Area',
                            style: AppTheme.lightTheme.textTheme.labelSmall
                                ?.copyWith(
                              color: AppTheme.primaryLight,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 2.h),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _timeRanges
                  .map((range) => _buildTimeRangeChip(range, isDarkMode))
                  .toList(),
            ),
          ),
          SizedBox(height: 3.h),
          SizedBox(
            height: 40.h,
            child: widget.chartData.isNotEmpty
                ? _buildChart(isDarkMode)
                : _buildEmptyChart(isDarkMode),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeRangeChip(String range, bool isDarkMode) {
    final bool isSelected = widget.selectedTimeRange == range;

    return GestureDetector(
      onTap: () => widget.onTimeRangeChanged(range),
      child: Container(
        margin: EdgeInsets.only(right: 2.w),
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryLight
              : (isDarkMode ? AppTheme.surfaceDark : AppTheme.surfaceLight),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryLight
                : (isDarkMode ? AppTheme.dividerDark : AppTheme.dividerLight),
            width: 1,
          ),
        ),
        child: Text(
          range,
          style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
            color: isSelected
                ? AppTheme.onPrimaryLight
                : (isDarkMode
                    ? AppTheme.textPrimaryDark
                    : AppTheme.textPrimaryLight),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildChart(bool isDarkMode) {
    final spots = widget.chartData.asMap().entries.map((entry) {
      return FlSpot(
        entry.key.toDouble(),
        (entry.value["waterLevel"] as double),
      );
    }).toList();

    return _isAreaChart
        ? _buildAreaChart(spots, isDarkMode)
        : _buildLineChart(spots, isDarkMode);
  }

  Widget _buildLineChart(List<FlSpot> spots, bool isDarkMode) {
    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          horizontalInterval: 1,
          verticalInterval: 1,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: isDarkMode ? AppTheme.dividerDark : AppTheme.dividerLight,
              strokeWidth: 1,
            );
          },
          getDrawingVerticalLine: (value) {
            return FlLine(
              color: isDarkMode ? AppTheme.dividerDark : AppTheme.dividerLight,
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval:
                  spots.length > 10 ? (spots.length / 5).floorToDouble() : 1,
              getTitlesWidget: (value, meta) {
                if (value.toInt() < widget.chartData.length) {
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    child: Text(
                      widget.chartData[value.toInt()]["date"] as String,
                      style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                        color: isDarkMode
                            ? AppTheme.textSecondaryDark
                            : AppTheme.textSecondaryLight,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 5,
              reservedSize: 42,
              getTitlesWidget: (value, meta) {
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  child: Text(
                    '${value.toInt()}m',
                    style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                      color: isDarkMode
                          ? AppTheme.textSecondaryDark
                          : AppTheme.textSecondaryLight,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(
            color: isDarkMode ? AppTheme.dividerDark : AppTheme.dividerLight,
          ),
        ),
        minX: 0,
        maxX: spots.isNotEmpty ? (spots.length - 1).toDouble() : 0,
        minY: spots.isNotEmpty
            ? spots.map((e) => e.y).reduce((a, b) => a < b ? a : b) - 5
            : 0,
        maxY: spots.isNotEmpty
            ? spots.map((e) => e.y).reduce((a, b) => a > b ? a : b) + 5
            : 100,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryLight,
                AppTheme.secondaryLight,
              ],
            ),
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 4,
                  color: AppTheme.primaryLight,
                  strokeWidth: 2,
                  strokeColor:
                      isDarkMode ? AppTheme.cardDark : AppTheme.cardLight,
                );
              },
            ),
            belowBarData: BarAreaData(show: false),
          ),
        ],
        lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
            tooltipBgColor: isDarkMode ? AppTheme.cardDark : AppTheme.cardLight,
            getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
              return touchedBarSpots.map((barSpot) {
                final flSpot = barSpot;
                if (flSpot.x.toInt() < widget.chartData.length) {
                  final data = widget.chartData[flSpot.x.toInt()];
                  return LineTooltipItem(
                    '${data["date"]}\n${flSpot.y.toStringAsFixed(1)}m\n${data["timestamp"]}',
                    AppTheme.lightTheme.textTheme.labelSmall!.copyWith(
                      color: isDarkMode
                          ? AppTheme.textPrimaryDark
                          : AppTheme.textPrimaryLight,
                    ),
                  );
                }
                return null;
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildAreaChart(List<FlSpot> spots, bool isDarkMode) {
    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          horizontalInterval: 1,
          verticalInterval: 1,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: isDarkMode ? AppTheme.dividerDark : AppTheme.dividerLight,
              strokeWidth: 1,
            );
          },
          getDrawingVerticalLine: (value) {
            return FlLine(
              color: isDarkMode ? AppTheme.dividerDark : AppTheme.dividerLight,
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval:
                  spots.length > 10 ? (spots.length / 5).floorToDouble() : 1,
              getTitlesWidget: (value, meta) {
                if (value.toInt() < widget.chartData.length) {
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    child: Text(
                      widget.chartData[value.toInt()]["date"] as String,
                      style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                        color: isDarkMode
                            ? AppTheme.textSecondaryDark
                            : AppTheme.textSecondaryLight,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 5,
              reservedSize: 42,
              getTitlesWidget: (value, meta) {
                return SideTitleWidget(
                  axisSide: meta.axisSide,
                  child: Text(
                    '${value.toInt()}m',
                    style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                      color: isDarkMode
                          ? AppTheme.textSecondaryDark
                          : AppTheme.textSecondaryLight,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(
            color: isDarkMode ? AppTheme.dividerDark : AppTheme.dividerLight,
          ),
        ),
        minX: 0,
        maxX: spots.isNotEmpty ? (spots.length - 1).toDouble() : 0,
        minY: spots.isNotEmpty
            ? spots.map((e) => e.y).reduce((a, b) => a < b ? a : b) - 5
            : 0,
        maxY: spots.isNotEmpty
            ? spots.map((e) => e.y).reduce((a, b) => a > b ? a : b) + 5
            : 100,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryLight,
                AppTheme.secondaryLight,
              ],
            ),
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryLight.withValues(alpha: 0.3),
                  AppTheme.secondaryLight.withValues(alpha: 0.1),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
            tooltipBgColor: isDarkMode ? AppTheme.cardDark : AppTheme.cardLight,
            getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
              return touchedBarSpots.map((barSpot) {
                final flSpot = barSpot;
                if (flSpot.x.toInt() < widget.chartData.length) {
                  final data = widget.chartData[flSpot.x.toInt()];
                  return LineTooltipItem(
                    '${data["date"]}\n${flSpot.y.toStringAsFixed(1)}m\n${data["timestamp"]}',
                    AppTheme.lightTheme.textTheme.labelSmall!.copyWith(
                      color: isDarkMode
                          ? AppTheme.textPrimaryDark
                          : AppTheme.textPrimaryLight,
                    ),
                  );
                }
                return null;
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyChart(bool isDarkMode) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: 'show_chart',
            color: isDarkMode
                ? AppTheme.textSecondaryDark
                : AppTheme.textSecondaryLight,
            size: 48,
          ),
          SizedBox(height: 2.h),
          Text(
            'No data available for selected time range',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: isDarkMode
                  ? AppTheme.textSecondaryDark
                  : AppTheme.textSecondaryLight,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}