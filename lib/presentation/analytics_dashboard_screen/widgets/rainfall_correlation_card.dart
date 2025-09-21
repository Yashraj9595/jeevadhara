import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class RainfallCorrelationCard extends StatefulWidget {
  final String selectedRegion;
  final DateTimeRange dateRange;
  final VoidCallback onExport;

  const RainfallCorrelationCard({
    Key? key,
    required this.selectedRegion,
    required this.dateRange,
    required this.onExport,
  }) : super(key: key);

  @override
  State<RainfallCorrelationCard> createState() =>
      _RainfallCorrelationCardState();
}

class _RainfallCorrelationCardState extends State<RainfallCorrelationCard> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _correlationData = [];
  double _correlationCoefficient = 0.0;

  @override
  void initState() {
    super.initState();
    _loadCorrelationData();
  }

  @override
  void didUpdateWidget(RainfallCorrelationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedRegion != widget.selectedRegion ||
        oldWidget.dateRange != widget.dateRange) {
      _loadCorrelationData();
    }
  }

  Future<void> _loadCorrelationData() async {
    setState(() => _isLoading = true);

    await Future.delayed(const Duration(milliseconds: 700));

    // Mock rainfall vs groundwater correlation data
    final mockData = [
      {"rainfall": 12.5, "waterLevel": 45.2, "month": "Jan"},
      {"rainfall": 8.3, "waterLevel": 38.7, "month": "Feb"},
      {"rainfall": 15.7, "waterLevel": 52.1, "month": "Mar"},
      {"rainfall": 22.1, "waterLevel": 67.8, "month": "Apr"},
      {"rainfall": 35.4, "waterLevel": 89.3, "month": "May"},
      {"rainfall": 78.9, "waterLevel": 156.7, "month": "Jun"},
      {"rainfall": 145.2, "waterLevel": 234.5, "month": "Jul"},
      {"rainfall": 132.6, "waterLevel": 198.2, "month": "Aug"},
      {"rainfall": 98.7, "waterLevel": 167.4, "month": "Sep"},
      {"rainfall": 45.3, "waterLevel": 78.9, "month": "Oct"},
      {"rainfall": 18.2, "waterLevel": 34.6, "month": "Nov"},
      {"rainfall": 9.8, "waterLevel": 28.1, "month": "Dec"},
    ];

    setState(() {
      _correlationData = mockData;
      _correlationCoefficient = 0.87; // Strong positive correlation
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
            _buildCorrelationMetrics(),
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
                'Rainfall vs Groundwater Correlation',
                style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 0.5.h),
              Text(
                'IMD Data Analysis - ${widget.selectedRegion}',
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
          onPressed: _loadCorrelationData,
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
      child: ScatterChart(
        ScatterChartData(
          scatterSpots: _correlationData.map((data) {
            return ScatterSpot(
              (data["rainfall"] as double),
              (data["waterLevel"] as double),
              color: AppTheme.lightTheme.primaryColor,
              radius: 6,
            );
          }).toList(),
          minX: 0,
          maxX: 160,
          minY: 0,
          maxY: 250,
          borderData: FlBorderData(
            show: true,
            border: Border.all(
              color: AppTheme.lightTheme.dividerColor,
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: true,
            horizontalInterval: 50,
            verticalInterval: 40,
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
                interval: 40,
                getTitlesWidget: (double value, TitleMeta meta) {
                  return Text(
                    '${value.toInt()}mm',
                    style: AppTheme.lightTheme.textTheme.bodySmall,
                  );
                },
                reservedSize: 30,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 50,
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
          scatterTouchData: ScatterTouchData(
            enabled: true,
            touchTooltipData: ScatterTouchTooltipData(
              tooltipBgColor: AppTheme.lightTheme.colorScheme.surface,
              tooltipRoundedRadius: 8,
              getTooltipItems: (ScatterSpot touchedBarSpot) {
                final index = _correlationData.indexWhere((data) =>
                    (data["rainfall"] as double) == touchedBarSpot.x &&
                    (data["waterLevel"] as double) == touchedBarSpot.y);

                if (index != -1) {
                  final data = _correlationData[index];
                  return ScatterTooltipItem(
                    '${data["month"]}\nRainfall: ${touchedBarSpot.x.toStringAsFixed(1)}mm\nWater Level: ${touchedBarSpot.y.toStringAsFixed(1)}m',
                    textStyle:
                        AppTheme.lightTheme.textTheme.bodySmall!.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                    ),
                  );
                }
                return ScatterTooltipItem('');
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCorrelationMetrics() {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  'Correlation Coefficient',
                  _correlationCoefficient.toStringAsFixed(2),
                  _getCorrelationColor(),
                  'analytics',
                ),
              ),
              Container(
                width: 1,
                height: 4.h,
                color: AppTheme.lightTheme.dividerColor,
              ),
              Expanded(
                child: _buildMetricItem(
                  'Relationship',
                  _getCorrelationStrength(),
                  _getCorrelationColor(),
                  'trending_up',
                ),
              ),
              Container(
                width: 1,
                height: 4.h,
                color: AppTheme.lightTheme.dividerColor,
              ),
              Expanded(
                child: _buildMetricItem(
                  'Data Points',
                  _correlationData.length.toString(),
                  AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  'scatter_plot',
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          _buildAxisLabels(),
        ],
      ),
    );
  }

  Widget _buildMetricItem(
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

  Widget _buildAxisLabels() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomIconWidget(
              iconName: 'water_drop',
              color: AppTheme.lightTheme.primaryColor,
              size: 16,
            ),
            SizedBox(width: 1.w),
            Text(
              'X-Axis: Rainfall (mm)',
              style: AppTheme.lightTheme.textTheme.bodySmall,
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomIconWidget(
              iconName: 'height',
              color: AppTheme.lightTheme.colorScheme.secondary,
              size: 16,
            ),
            SizedBox(width: 1.w),
            Text(
              'Y-Axis: Water Level (m)',
              style: AppTheme.lightTheme.textTheme.bodySmall,
            ),
          ],
        ),
      ],
    );
  }

  Color _getCorrelationColor() {
    if (_correlationCoefficient >= 0.7) {
      return AppTheme.lightTheme.colorScheme.tertiary; // Strong positive
    } else if (_correlationCoefficient >= 0.3) {
      return AppTheme.lightTheme.primaryColor; // Moderate positive
    } else if (_correlationCoefficient >= -0.3) {
      return AppTheme.lightTheme.colorScheme.onSurfaceVariant; // Weak
    } else if (_correlationCoefficient >= -0.7) {
      return Colors.orange; // Moderate negative
    } else {
      return AppTheme.lightTheme.colorScheme.error; // Strong negative
    }
  }

  String _getCorrelationStrength() {
    if (_correlationCoefficient >= 0.7) {
      return 'Strong Positive';
    } else if (_correlationCoefficient >= 0.3) {
      return 'Moderate Positive';
    } else if (_correlationCoefficient >= -0.3) {
      return 'Weak';
    } else if (_correlationCoefficient >= -0.7) {
      return 'Moderate Negative';
    } else {
      return 'Strong Negative';
    }
  }
}