import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SeasonalPatternsWidget extends StatelessWidget {
  final List<Map<String, dynamic>> seasonalData;

  const SeasonalPatternsWidget({
    Key? key,
    required this.seasonalData,
  }) : super(key: key);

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
          Text(
            'Seasonal Patterns',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              color: isDarkMode
                  ? AppTheme.textPrimaryDark
                  : AppTheme.textPrimaryLight,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          SizedBox(
            height: 30.h,
            child: seasonalData.isNotEmpty
                ? _buildSeasonalChart(isDarkMode)
                : _buildEmptyChart(isDarkMode),
          ),
          SizedBox(height: 2.h),
          _buildSeasonalLegend(isDarkMode),
        ],
      ),
    );
  }

  Widget _buildSeasonalChart(bool isDarkMode) {
    final currentYearSpots = seasonalData.asMap().entries.map((entry) {
      return FlSpot(
        entry.key.toDouble(),
        (entry.value["currentYear"] as double),
      );
    }).toList();

    final previousYearSpots = seasonalData.asMap().entries.map((entry) {
      return FlSpot(
        entry.key.toDouble(),
        (entry.value["previousYear"] as double),
      );
    }).toList();

    final averageSpots = seasonalData.asMap().entries.map((entry) {
      return FlSpot(
        entry.key.toDouble(),
        (entry.value["average"] as double),
      );
    }).toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          horizontalInterval: 5,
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
              interval: 1,
              getTitlesWidget: (value, meta) {
                if (value.toInt() < seasonalData.length) {
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    child: Text(
                      seasonalData[value.toInt()]["month"] as String,
                      style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                        color: isDarkMode
                            ? AppTheme.textSecondaryDark
                            : AppTheme.textSecondaryLight,
                        fontSize: 10.sp,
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
        maxX: (seasonalData.length - 1).toDouble(),
        minY: 0,
        maxY: 100,
        lineBarsData: [
          // Current Year Line
          LineChartBarData(
            spots: currentYearSpots,
            isCurved: true,
            color: AppTheme.primaryLight,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 3,
                  color: AppTheme.primaryLight,
                  strokeWidth: 1,
                  strokeColor:
                      isDarkMode ? AppTheme.cardDark : AppTheme.cardLight,
                );
              },
            ),
            belowBarData: BarAreaData(show: false),
          ),
          // Previous Year Line
          LineChartBarData(
            spots: previousYearSpots,
            isCurved: true,
            color: AppTheme.secondaryLight,
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 2,
                  color: AppTheme.secondaryLight,
                  strokeWidth: 1,
                  strokeColor:
                      isDarkMode ? AppTheme.cardDark : AppTheme.cardLight,
                );
              },
            ),
            belowBarData: BarAreaData(show: false),
          ),
          // Average Line
          LineChartBarData(
            spots: averageSpots,
            isCurved: false,
            color: AppTheme.warningLight,
            barWidth: 2,
            isStrokeCapRound: true,
            dashArray: [5, 5],
            dotData: const FlDotData(show: false),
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
                if (flSpot.x.toInt() < seasonalData.length) {
                  final data = seasonalData[flSpot.x.toInt()];
                  String label = '';
                  if (barSpot.barIndex == 0) {
                    label = 'Current: ${flSpot.y.toStringAsFixed(1)}m';
                  } else if (barSpot.barIndex == 1) {
                    label = 'Previous: ${flSpot.y.toStringAsFixed(1)}m';
                  } else {
                    label = 'Average: ${flSpot.y.toStringAsFixed(1)}m';
                  }
                  return LineTooltipItem(
                    '${data["month"]}\n$label',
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
            iconName: 'calendar_today',
            color: isDarkMode
                ? AppTheme.textSecondaryDark
                : AppTheme.textSecondaryLight,
            size: 48,
          ),
          SizedBox(height: 2.h),
          Text(
            'No seasonal data available',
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

  Widget _buildSeasonalLegend(bool isDarkMode) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildLegendItem('Current Year', AppTheme.primaryLight, isDarkMode),
        _buildLegendItem('Previous Year', AppTheme.secondaryLight, isDarkMode),
        _buildLegendItem('5-Year Average', AppTheme.warningLight, isDarkMode),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color, bool isDarkMode) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 3.w,
          height: 3.w,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 1.w),
        Text(
          label,
          style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
            color: isDarkMode
                ? AppTheme.textSecondaryDark
                : AppTheme.textSecondaryLight,
            fontSize: 10.sp,
          ),
        ),
      ],
    );
  }
}