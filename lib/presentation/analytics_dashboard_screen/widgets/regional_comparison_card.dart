import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class RegionalComparisonCard extends StatefulWidget {
  final String selectedRegion;
  final DateTimeRange dateRange;
  final VoidCallback onExport;

  const RegionalComparisonCard({
    Key? key,
    required this.selectedRegion,
    required this.dateRange,
    required this.onExport,
  }) : super(key: key);

  @override
  State<RegionalComparisonCard> createState() => _RegionalComparisonCardState();
}

class _RegionalComparisonCardState extends State<RegionalComparisonCard> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _comparisonData = [];

  @override
  void initState() {
    super.initState();
    _loadComparisonData();
  }

  @override
  void didUpdateWidget(RegionalComparisonCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedRegion != widget.selectedRegion ||
        oldWidget.dateRange != widget.dateRange) {
      _loadComparisonData();
    }
  }

  Future<void> _loadComparisonData() async {
    setState(() => _isLoading = true);

    await Future.delayed(const Duration(milliseconds: 600));

    // Mock regional comparison data
    final mockData = [
      {
        "region": "North India",
        "currentLevel": 45.2,
        "previousLevel": 52.1,
        "change": -6.9
      },
      {
        "region": "South India",
        "currentLevel": 38.7,
        "previousLevel": 35.4,
        "change": 3.3
      },
      {
        "region": "East India",
        "currentLevel": 67.8,
        "previousLevel": 61.2,
        "change": 6.6
      },
      {
        "region": "West India",
        "currentLevel": 34.5,
        "previousLevel": 41.8,
        "change": -7.3
      },
      {
        "region": "Central India",
        "currentLevel": 56.3,
        "previousLevel": 58.9,
        "change": -2.6
      },
      {
        "region": "Northeast",
        "currentLevel": 78.9,
        "previousLevel": 72.4,
        "change": 6.5
      },
    ];

    setState(() {
      _comparisonData = mockData;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            SizedBox(height: 2.h),
            _isLoading ? _buildLoadingSkeleton() : _buildChart(),
            SizedBox(height: 2.h),
            _buildLegend(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Regional Water Level Comparison',
                style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 0.5.h),
              Text(
                'Current vs Previous Year (meters)',
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: widget.onExport,
          icon: CustomIconWidget(
            iconName: 'download',
            color: AppTheme.lightTheme.primaryColor,
            size: 24,
          ),
          tooltip: 'Export Data',
        ),
        IconButton(
          onPressed: _loadComparisonData,
          icon: CustomIconWidget(
            iconName: 'refresh',
            color: AppTheme.lightTheme.primaryColor,
            size: 24,
          ),
          tooltip: 'Refresh',
        ),
      ],
    );
  }

  Widget _buildLoadingSkeleton() {
    return Container(
      height: 35.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: CircularProgressIndicator(
          color: AppTheme.lightTheme.primaryColor,
        ),
      ),
    );
  }

  Widget _buildChart() {
    return Container(
      height: 35.h,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 90,
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              tooltipBgColor: AppTheme.lightTheme.colorScheme.surface,
              tooltipRoundedRadius: 8,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final data = _comparisonData[group.x.toInt()];
                final isCurrentLevel = rodIndex == 0;
                final value = isCurrentLevel
                    ? data["currentLevel"]
                    : data["previousLevel"];
                final label = isCurrentLevel ? "Current" : "Previous";

                return BarTooltipItem(
                  '${data["region"]}\n$label: ${value.toStringAsFixed(1)}m',
                  AppTheme.lightTheme.textTheme.bodySmall!.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (double value, TitleMeta meta) {
                  if (value.toInt() >= 0 &&
                      value.toInt() < _comparisonData.length) {
                    final region =
                        (_comparisonData[value.toInt()]["region"] as String)
                            .split(' ')
                            .first;
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      child: Text(
                        region,
                        style: AppTheme.lightTheme.textTheme.bodySmall,
                      ),
                    );
                  }
                  return Container();
                },
                reservedSize: 30,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 20,
                getTitlesWidget: (double value, TitleMeta meta) {
                  return Text(
                    '${value.toInt()}m',
                    style: AppTheme.lightTheme.textTheme.bodySmall,
                  );
                },
                reservedSize: 40,
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(
              color: AppTheme.lightTheme.dividerColor,
            ),
          ),
          barGroups: _comparisonData.asMap().entries.map((entry) {
            final index = entry.key;
            final data = entry.value;
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: (data["currentLevel"] as double),
                  color: AppTheme.lightTheme.primaryColor,
                  width: 3.w,
                  borderRadius: BorderRadius.circular(4),
                ),
                BarChartRodData(
                  toY: (data["previousLevel"] as double),
                  color: AppTheme.lightTheme.colorScheme.secondary,
                  width: 3.w,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            );
          }).toList(),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 20,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: AppTheme.lightTheme.dividerColor,
                strokeWidth: 1,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildLegendItem(
                'Current Year',
                AppTheme.lightTheme.primaryColor,
              ),
              _buildLegendItem(
                'Previous Year',
                AppTheme.lightTheme.colorScheme.secondary,
              ),
            ],
          ),
          SizedBox(height: 2.h),
          _buildChangesSummary(),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(width: 2.w),
        Text(
          label,
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildChangesSummary() {
    if (_comparisonData.isEmpty) return Container();

    final positiveChanges =
        _comparisonData.where((data) => (data["change"] as double) > 0).length;
    final negativeChanges =
        _comparisonData.where((data) => (data["change"] as double) < 0).length;

    return Row(
      children: [
        Expanded(
          child: _buildSummaryItem(
            'Improved',
            positiveChanges.toString(),
            AppTheme.lightTheme.colorScheme.tertiary,
            'trending_up',
          ),
        ),
        Container(
          width: 1,
          height: 4.h,
          color: AppTheme.lightTheme.dividerColor,
        ),
        Expanded(
          child: _buildSummaryItem(
            'Declined',
            negativeChanges.toString(),
            AppTheme.lightTheme.colorScheme.error,
            'trending_down',
          ),
        ),
        Container(
          width: 1,
          height: 4.h,
          color: AppTheme.lightTheme.dividerColor,
        ),
        Expanded(
          child: _buildSummaryItem(
            'Total Regions',
            _comparisonData.length.toString(),
            AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            'location_on',
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryItem(
      String label, String value, Color color, String iconName) {
    return Column(
      children: [
        CustomIconWidget(
          iconName: iconName,
          color: color,
          size: 20,
        ),
        SizedBox(height: 0.5.h),
        Text(
          value,
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: color,
          ),
          textAlign: TextAlign.center,
        ),
        Text(
          label,
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
