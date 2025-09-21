import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class AnomalyDetectionCard extends StatefulWidget {
  final String selectedRegion;
  final DateTimeRange dateRange;
  final VoidCallback onExport;

  const AnomalyDetectionCard({
    Key? key,
    required this.selectedRegion,
    required this.dateRange,
    required this.onExport,
  }) : super(key: key);

  @override
  State<AnomalyDetectionCard> createState() => _AnomalyDetectionCardState();
}

class _AnomalyDetectionCardState extends State<AnomalyDetectionCard> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _anomalyData = [];
  int _totalAnomalies = 0;
  int _criticalAnomalies = 0;

  @override
  void initState() {
    super.initState();
    _loadAnomalyData();
  }

  @override
  void didUpdateWidget(AnomalyDetectionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedRegion != widget.selectedRegion ||
        oldWidget.dateRange != widget.dateRange) {
      _loadAnomalyData();
    }
  }

  Future<void> _loadAnomalyData() async {
    setState(() => _isLoading = true);

    await Future.delayed(const Duration(milliseconds: 900));

    // Mock ML anomaly detection data
    final mockData = [
      {
        "day": 1,
        "waterLevel": 45.2,
        "isAnomaly": false,
        "severity": "normal",
        "confidence": 0.95
      },
      {
        "day": 2,
        "waterLevel": 44.8,
        "isAnomaly": false,
        "severity": "normal",
        "confidence": 0.92
      },
      {
        "day": 3,
        "waterLevel": 43.1,
        "isAnomaly": false,
        "severity": "normal",
        "confidence": 0.89
      },
      {
        "day": 4,
        "waterLevel": 38.7,
        "isAnomaly": true,
        "severity": "moderate",
        "confidence": 0.87
      },
      {
        "day": 5,
        "waterLevel": 42.3,
        "isAnomaly": false,
        "severity": "normal",
        "confidence": 0.91
      },
      {
        "day": 6,
        "waterLevel": 41.9,
        "isAnomaly": false,
        "severity": "normal",
        "confidence": 0.94
      },
      {
        "day": 7,
        "waterLevel": 35.2,
        "isAnomaly": true,
        "severity": "critical",
        "confidence": 0.96
      },
      {
        "day": 8,
        "waterLevel": 43.8,
        "isAnomaly": false,
        "severity": "normal",
        "confidence": 0.88
      },
      {
        "day": 9,
        "waterLevel": 44.1,
        "isAnomaly": false,
        "severity": "normal",
        "confidence": 0.93
      },
      {
        "day": 10,
        "waterLevel": 39.5,
        "isAnomaly": true,
        "severity": "moderate",
        "confidence": 0.85
      },
      {
        "day": 11,
        "waterLevel": 45.7,
        "isAnomaly": false,
        "severity": "normal",
        "confidence": 0.97
      },
      {
        "day": 12,
        "waterLevel": 46.2,
        "isAnomaly": false,
        "severity": "normal",
        "confidence": 0.94
      },
      {
        "day": 13,
        "waterLevel": 33.1,
        "isAnomaly": true,
        "severity": "critical",
        "confidence": 0.98
      },
      {
        "day": 14,
        "waterLevel": 44.5,
        "isAnomaly": false,
        "severity": "normal",
        "confidence": 0.92
      },
      {
        "day": 15,
        "waterLevel": 43.9,
        "isAnomaly": false,
        "severity": "normal",
        "confidence": 0.90
      },
    ];

    final anomalies =
        mockData.where((data) => data["isAnomaly"] as bool).toList();
    final criticalAnomalies =
        anomalies.where((data) => data["severity"] == "critical").toList();

    setState(() {
      _anomalyData = mockData;
      _totalAnomalies = anomalies.length;
      _criticalAnomalies = criticalAnomalies.length;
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
            _buildAnomalyMetrics(),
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
                'ML Anomaly Detection',
                style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 0.5.h),
              Text(
                'AI-powered water level anomaly analysis',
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
          onPressed: _loadAnomalyData,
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: AppTheme.lightTheme.primaryColor,
            ),
            SizedBox(height: 2.h),
            Text(
              'Running ML Analysis...',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart() {
    return Container(
      height: 35.h,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: true,
            horizontalInterval: 10,
            verticalInterval: 3,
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
                interval: 3,
                getTitlesWidget: (double value, TitleMeta meta) {
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    child: Text(
                      'Day ${value.toInt()}',
                      style: AppTheme.lightTheme.textTheme.bodySmall,
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 10,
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
          minX: 1,
          maxX: _anomalyData.length.toDouble(),
          minY: 30,
          maxY: 50,
          lineBarsData: [
            LineChartBarData(
              spots: _anomalyData.map((data) {
                return FlSpot(
                  (data["day"] as int).toDouble(),
                  (data["waterLevel"] as double),
                );
              }).toList(),
              isCurved: true,
              color: AppTheme.lightTheme.primaryColor,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  final data = _anomalyData[index];
                  final isAnomaly = data["isAnomaly"] as bool;
                  final severity = data["severity"] as String;

                  Color dotColor = AppTheme.lightTheme.primaryColor;
                  double radius = 4;

                  if (isAnomaly) {
                    radius = 6;
                    if (severity == "critical") {
                      dotColor = AppTheme.lightTheme.colorScheme.error;
                    } else if (severity == "moderate") {
                      dotColor = Colors.orange;
                    }
                  }

                  return FlDotCirclePainter(
                    radius: radius,
                    color: dotColor,
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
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
                  final index = barSpot.x.toInt() - 1;
                  if (index >= 0 && index < _anomalyData.length) {
                    final data = _anomalyData[index];
                    final isAnomaly = data["isAnomaly"] as bool;
                    final confidence = data["confidence"] as double;
                    final severity = data["severity"] as String;

                    return LineTooltipItem(
                      'Day ${data["day"]}\nLevel: ${barSpot.y.toStringAsFixed(1)}m\n${isAnomaly ? "⚠️ Anomaly ($severity)" : "✅ Normal"}\nConfidence: ${(confidence * 100).toStringAsFixed(0)}%',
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

  Widget _buildAnomalyMetrics() {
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
                  'Total Anomalies',
                  _totalAnomalies.toString(),
                  Colors.orange,
                  'warning',
                ),
              ),
              Container(
                width: 1,
                height: 4.h,
                color: AppTheme.lightTheme.dividerColor,
              ),
              Expanded(
                child: _buildMetricItem(
                  'Critical',
                  _criticalAnomalies.toString(),
                  AppTheme.lightTheme.colorScheme.error,
                  'error',
                ),
              ),
              Container(
                width: 1,
                height: 4.h,
                color: AppTheme.lightTheme.dividerColor,
              ),
              Expanded(
                child: _buildMetricItem(
                  'Detection Rate',
                  '${((_totalAnomalies / _anomalyData.length) * 100).toStringAsFixed(1)}%',
                  AppTheme.lightTheme.primaryColor,
                  'analytics',
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          _buildLegend(),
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

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildLegendItem(
          'Normal',
          AppTheme.lightTheme.primaryColor,
          4,
        ),
        _buildLegendItem(
          'Moderate Anomaly',
          Colors.orange,
          6,
        ),
        _buildLegendItem(
          'Critical Anomaly',
          AppTheme.lightTheme.colorScheme.error,
          6,
        ),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color, double size) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 1),
          ),
        ),
        SizedBox(width: 1.w),
        Text(
          label,
          style: AppTheme.lightTheme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
