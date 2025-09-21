import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class AquiferRechargeCard extends StatefulWidget {
  final String selectedRegion;
  final DateTimeRange dateRange;
  final VoidCallback onExport;

  const AquiferRechargeCard({
    Key? key,
    required this.selectedRegion,
    required this.dateRange,
    required this.onExport,
  }) : super(key: key);

  @override
  State<AquiferRechargeCard> createState() => _AquiferRechargeCardState();
}

class _AquiferRechargeCardState extends State<AquiferRechargeCard> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _rechargeData = [];

  @override
  void initState() {
    super.initState();
    _loadRechargeData();
  }

  @override
  void didUpdateWidget(AquiferRechargeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedRegion != widget.selectedRegion ||
        oldWidget.dateRange != widget.dateRange) {
      _loadRechargeData();
    }
  }

  Future<void> _loadRechargeData() async {
    setState(() => _isLoading = true);

    // Simulate API call with realistic delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Mock aquifer recharge data based on region and date range
    final mockData = [
      {"month": "Jan", "recharge": 45.2, "rainfall": 12.5},
      {"month": "Feb", "recharge": 38.7, "rainfall": 8.3},
      {"month": "Mar", "recharge": 52.1, "rainfall": 15.7},
      {"month": "Apr", "recharge": 67.8, "rainfall": 22.1},
      {"month": "May", "recharge": 89.3, "rainfall": 35.4},
      {"month": "Jun", "recharge": 156.7, "rainfall": 78.9},
      {"month": "Jul", "recharge": 234.5, "rainfall": 145.2},
      {"month": "Aug", "recharge": 198.2, "rainfall": 132.6},
      {"month": "Sep", "recharge": 167.4, "rainfall": 98.7},
      {"month": "Oct", "recharge": 78.9, "rainfall": 45.3},
      {"month": "Nov", "recharge": 34.6, "rainfall": 18.2},
      {"month": "Dec", "recharge": 28.1, "rainfall": 9.8},
    ];

    setState(() {
      _rechargeData = mockData;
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
            _buildMetrics(),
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
                'Aquifer Recharge Estimation',
                style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 0.5.h),
              Text(
                'Region: ${widget.selectedRegion}',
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
          onPressed: _loadRechargeData,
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
      height: 30.h,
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
      height: 30.h,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: true,
            horizontalInterval: 50,
            verticalInterval: 1,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: AppTheme.lightTheme.dividerColor,
                strokeWidth: 1,
              );
            },
            getDrawingVerticalLine: (value) {
              return FlLine(
                color: AppTheme.lightTheme.dividerColor,
                strokeWidth: 1,
              );
            },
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
                reservedSize: 30,
                interval: 1,
                getTitlesWidget: (double value, TitleMeta meta) {
                  if (value.toInt() >= 0 &&
                      value.toInt() < _rechargeData.length) {
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      child: Text(
                        (_rechargeData[value.toInt()]["month"] as String),
                        style: AppTheme.lightTheme.textTheme.bodySmall,
                      ),
                    );
                  }
                  return Container();
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 50,
                getTitlesWidget: (double value, TitleMeta meta) {
                  return Text(
                    '${value.toInt()}mm',
                    style: AppTheme.lightTheme.textTheme.bodySmall,
                  );
                },
                reservedSize: 42,
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(
              color: AppTheme.lightTheme.dividerColor,
            ),
          ),
          minX: 0,
          maxX: (_rechargeData.length - 1).toDouble(),
          minY: 0,
          maxY: 250,
          lineBarsData: [
            LineChartBarData(
              spots: _rechargeData.asMap().entries.map((entry) {
                return FlSpot(
                  entry.key.toDouble(),
                  (entry.value["recharge"] as double),
                );
              }).toList(),
              isCurved: true,
              gradient: LinearGradient(
                colors: [
                  AppTheme.lightTheme.primaryColor,
                  AppTheme.lightTheme.colorScheme.secondary,
                ],
              ),
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 4,
                    color: AppTheme.lightTheme.primaryColor,
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3),
                    AppTheme.lightTheme.colorScheme.secondary
                        .withValues(alpha: 0.1),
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
              tooltipBgColor: AppTheme.lightTheme.colorScheme.surface,
              tooltipRoundedRadius: 8,
              getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                return touchedBarSpots.map((barSpot) {
                  final flSpot = barSpot;
                  final dataIndex = flSpot.x.toInt();
                  if (dataIndex >= 0 && dataIndex < _rechargeData.length) {
                    final data = _rechargeData[dataIndex];
                    return LineTooltipItem(
                      '${data["month"]}\nRecharge: ${flSpot.y.toStringAsFixed(1)}mm\nRainfall: ${data["rainfall"]}mm',
                      AppTheme.lightTheme.textTheme.bodySmall!.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurface,
                      ),
                    );
                  }
                  return null;
                }).toList();
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetrics() {
    if (_rechargeData.isEmpty) return Container();

    final totalRecharge = _rechargeData.fold<double>(
      0.0,
      (sum, item) => sum + (item["recharge"] as double),
    );
    final avgRecharge = totalRecharge / _rechargeData.length;
    final maxRecharge = _rechargeData
        .map((e) => e["recharge"] as double)
        .reduce((a, b) => a > b ? a : b);

    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildMetricItem(
              'Total Recharge',
              '${totalRecharge.toStringAsFixed(1)} mm',
              CustomIconWidget(
                iconName: 'water_drop',
                color: AppTheme.lightTheme.primaryColor,
                size: 20,
              ),
            ),
          ),
          Container(
            width: 1,
            height: 4.h,
            color: AppTheme.lightTheme.dividerColor,
          ),
          Expanded(
            child: _buildMetricItem(
              'Average',
              '${avgRecharge.toStringAsFixed(1)} mm',
              CustomIconWidget(
                iconName: 'trending_up',
                color: AppTheme.lightTheme.colorScheme.secondary,
                size: 20,
              ),
            ),
          ),
          Container(
            width: 1,
            height: 4.h,
            color: AppTheme.lightTheme.dividerColor,
          ),
          Expanded(
            child: _buildMetricItem(
              'Peak',
              '${maxRecharge.toStringAsFixed(1)} mm',
              CustomIconWidget(
                iconName: 'arrow_upward',
                color: AppTheme.lightTheme.colorScheme.tertiary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem(String label, String value, Widget icon) {
    return Column(
      children: [
        icon,
        SizedBox(height: 0.5.h),
        Text(
          value,
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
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
