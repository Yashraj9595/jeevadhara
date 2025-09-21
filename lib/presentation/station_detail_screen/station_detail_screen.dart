import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/current_status_widget.dart';
import './widgets/historical_data_widget.dart';
import './widgets/related_alerts_widget.dart';
import './widgets/seasonal_patterns_widget.dart';
import './widgets/station_info_card_widget.dart';
import './widgets/water_level_chart_widget.dart';

class StationDetailScreen extends StatefulWidget {
  const StationDetailScreen({Key? key}) : super(key: key);

  @override
  State<StationDetailScreen> createState() => _StationDetailScreenState();
}

class _StationDetailScreenState extends State<StationDetailScreen>
    with TickerProviderStateMixin {
  bool _isLoading = false;
  String _selectedTimeRange = '1M';
  late AnimationController _refreshController;
  late Animation<double> _refreshAnimation;

  // Mock data for the station
  final Map<String, dynamic> _stationData = {
    "stationId": "DWLR-MH-001",
    "name": "Pune Groundwater Monitoring Station",
    "latitude": "18.5204",
    "longitude": "73.8567",
    "elevation": "560",
    "lastReading": "45.2 meters",
    "lastUpdated": "2 minutes ago",
    "isRealTime": true,
  };

  final Map<String, dynamic> _statusData = {
    "currentLevel": 45.2,
    "previousLevel": 44.8,
    "status": "Normal",
    "quality": "Good",
    "weeklyTrend": "Rising",
    "reliability": 95,
  };

  final List<Map<String, dynamic>> _chartData = [
    {"date": "01/12", "waterLevel": 42.5, "timestamp": "01 Dec 2024, 10:00 AM"},
    {"date": "02/12", "waterLevel": 43.1, "timestamp": "02 Dec 2024, 10:00 AM"},
    {"date": "03/12", "waterLevel": 43.8, "timestamp": "03 Dec 2024, 10:00 AM"},
    {"date": "04/12", "waterLevel": 44.2, "timestamp": "04 Dec 2024, 10:00 AM"},
    {"date": "05/12", "waterLevel": 44.8, "timestamp": "05 Dec 2024, 10:00 AM"},
    {"date": "06/12", "waterLevel": 45.2, "timestamp": "06 Dec 2024, 10:00 AM"},
    {"date": "07/12", "waterLevel": 45.6, "timestamp": "07 Dec 2024, 10:00 AM"},
    {"date": "08/12", "waterLevel": 46.1, "timestamp": "08 Dec 2024, 10:00 AM"},
    {"date": "09/12", "waterLevel": 45.8, "timestamp": "09 Dec 2024, 10:00 AM"},
    {"date": "10/12", "waterLevel": 45.2, "timestamp": "10 Dec 2024, 10:00 AM"},
    {"date": "11/12", "waterLevel": 44.9, "timestamp": "11 Dec 2024, 10:00 AM"},
    {"date": "12/12", "waterLevel": 45.2, "timestamp": "12 Dec 2024, 10:00 AM"},
  ];

  final List<Map<String, dynamic>> _historicalData = [
    {
      "date": "12/12/24",
      "time": "10:00",
      "waterLevel": 45.2,
      "status": "Normal"
    },
    {
      "date": "12/12/24",
      "time": "09:00",
      "waterLevel": 45.1,
      "status": "Normal"
    },
    {
      "date": "12/12/24",
      "time": "08:00",
      "waterLevel": 45.0,
      "status": "Normal"
    },
    {
      "date": "11/12/24",
      "time": "23:00",
      "waterLevel": 44.9,
      "status": "Normal"
    },
    {
      "date": "11/12/24",
      "time": "22:00",
      "waterLevel": 44.8,
      "status": "Normal"
    },
    {
      "date": "11/12/24",
      "time": "21:00",
      "waterLevel": 44.7,
      "status": "Normal"
    },
    {
      "date": "11/12/24",
      "time": "20:00",
      "waterLevel": 44.6,
      "status": "Normal"
    },
    {
      "date": "11/12/24",
      "time": "19:00",
      "waterLevel": 44.5,
      "status": "Normal"
    },
    {
      "date": "11/12/24",
      "time": "18:00",
      "waterLevel": 44.4,
      "status": "Normal"
    },
    {
      "date": "11/12/24",
      "time": "17:00",
      "waterLevel": 44.3,
      "status": "Normal"
    },
    {
      "date": "11/12/24",
      "time": "16:00",
      "waterLevel": 44.2,
      "status": "Normal"
    },
    {
      "date": "11/12/24",
      "time": "15:00",
      "waterLevel": 44.1,
      "status": "Normal"
    },
    {
      "date": "11/12/24",
      "time": "14:00",
      "waterLevel": 44.0,
      "status": "Normal"
    },
    {
      "date": "11/12/24",
      "time": "13:00",
      "waterLevel": 43.9,
      "status": "Normal"
    },
    {
      "date": "11/12/24",
      "time": "12:00",
      "waterLevel": 43.8,
      "status": "Normal"
    },
    {
      "date": "11/12/24",
      "time": "11:00",
      "waterLevel": 43.7,
      "status": "Normal"
    },
    {
      "date": "11/12/24",
      "time": "10:00",
      "waterLevel": 43.6,
      "status": "Normal"
    },
    {
      "date": "11/12/24",
      "time": "09:00",
      "waterLevel": 43.5,
      "status": "Normal"
    },
    {
      "date": "11/12/24",
      "time": "08:00",
      "waterLevel": 43.4,
      "status": "Normal"
    },
    {
      "date": "10/12/24",
      "time": "23:00",
      "waterLevel": 43.3,
      "status": "Normal"
    },
    {
      "date": "10/12/24",
      "time": "22:00",
      "waterLevel": 43.2,
      "status": "Normal"
    },
    {
      "date": "10/12/24",
      "time": "21:00",
      "waterLevel": 43.1,
      "status": "Normal"
    },
    {"date": "10/12/24", "time": "20:00", "waterLevel": 43.0, "status": "Low"},
    {"date": "10/12/24", "time": "19:00", "waterLevel": 42.9, "status": "Low"},
    {"date": "10/12/24", "time": "18:00", "waterLevel": 42.8, "status": "Low"},
  ];

  final List<Map<String, dynamic>> _seasonalData = [
    {
      "month": "Jan",
      "currentYear": 38.5,
      "previousYear": 36.2,
      "average": 37.8
    },
    {
      "month": "Feb",
      "currentYear": 39.2,
      "previousYear": 37.1,
      "average": 38.5
    },
    {
      "month": "Mar",
      "currentYear": 40.8,
      "previousYear": 38.9,
      "average": 39.2
    },
    {
      "month": "Apr",
      "currentYear": 42.1,
      "previousYear": 40.5,
      "average": 41.1
    },
    {
      "month": "May",
      "currentYear": 43.5,
      "previousYear": 41.8,
      "average": 42.3
    },
    {
      "month": "Jun",
      "currentYear": 44.2,
      "previousYear": 42.6,
      "average": 43.1
    },
    {
      "month": "Jul",
      "currentYear": 46.8,
      "previousYear": 45.2,
      "average": 45.8
    },
    {
      "month": "Aug",
      "currentYear": 48.5,
      "previousYear": 47.1,
      "average": 47.2
    },
    {
      "month": "Sep",
      "currentYear": 47.2,
      "previousYear": 46.8,
      "average": 46.5
    },
    {
      "month": "Oct",
      "currentYear": 45.8,
      "previousYear": 45.1,
      "average": 45.2
    },
    {
      "month": "Nov",
      "currentYear": 44.6,
      "previousYear": 43.9,
      "average": 44.1
    },
    {
      "month": "Dec",
      "currentYear": 45.2,
      "previousYear": 44.2,
      "average": 44.8
    },
  ];

  final List<Map<String, dynamic>> _alerts = [
    {
      "id": "ALERT-001",
      "title": "Water Level Declining Trend",
      "description":
          "Water level has been declining for the past 3 days. Monitor closely for potential issues.",
      "severity": "Medium",
      "timestamp": "2 hours ago",
      "isAcknowledged": false,
    },
    {
      "id": "ALERT-002",
      "title": "Data Quality Check",
      "description":
          "Recent readings show minor inconsistencies. Sensor calibration recommended.",
      "severity": "Low",
      "timestamp": "1 day ago",
      "isAcknowledged": true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _refreshController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _refreshAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _refreshController,
      curve: Curves.easeInOut,
    ));
    _loadStationData();
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  Future<void> _loadStationData() async {
    setState(() => _isLoading = true);

    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 1500));

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _refreshData() async {
    _refreshController.forward();
    HapticFeedback.lightImpact();

    await _loadStationData();

    _refreshController.reset();
  }

  void _onTimeRangeChanged(String timeRange) {
    setState(() => _selectedTimeRange = timeRange);
    // In a real app, this would trigger a new API call with the selected time range
  }

  void _showActionSheet() {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDarkMode ? AppTheme.cardDark : AppTheme.cardLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color:
                    isDarkMode ? AppTheme.dividerDark : AppTheme.dividerLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Station Actions',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: isDarkMode
                    ? AppTheme.textPrimaryDark
                    : AppTheme.textPrimaryLight,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 3.h),
            _buildActionItem(
                'Export Data', 'file_download', () => _exportData()),
            _buildActionItem('Set Alert Threshold', 'notifications',
                () => _setAlertThreshold()),
            _buildActionItem('Share Report', 'share', () => _shareReport()),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  Widget _buildActionItem(String title, String iconName, VoidCallback onTap) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 4.w),
        margin: EdgeInsets.only(bottom: 1.h),
        decoration: BoxDecoration(
          color: isDarkMode ? AppTheme.surfaceDark : AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDarkMode ? AppTheme.dividerDark : AppTheme.dividerLight,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: iconName,
              color: AppTheme.primaryLight,
              size: 24,
            ),
            SizedBox(width: 4.w),
            Text(
              title,
              style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                color: isDarkMode
                    ? AppTheme.textPrimaryDark
                    : AppTheme.textPrimaryLight,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            CustomIconWidget(
              iconName: 'chevron_right',
              color: isDarkMode
                  ? AppTheme.textSecondaryDark
                  : AppTheme.textSecondaryLight,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  void _exportData() {
    // Implementation for exporting data
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Exporting station data...'),
        backgroundColor: AppTheme.primaryLight,
      ),
    );
  }

  void _setAlertThreshold() {
    // Implementation for setting alert threshold
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening alert threshold settings...'),
        backgroundColor: AppTheme.primaryLight,
      ),
    );
  }

  void _shareReport() {
    // Implementation for sharing report
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Preparing report for sharing...'),
        backgroundColor: AppTheme.primaryLight,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDarkMode ? AppTheme.backgroundDark : AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor:
            isDarkMode ? AppTheme.surfaceDark : AppTheme.primaryLight,
        foregroundColor:
            isDarkMode ? AppTheme.textPrimaryDark : AppTheme.onPrimaryLight,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: EdgeInsets.all(2.w),
            decoration: BoxDecoration(
              color: isDarkMode
                  ? AppTheme.primaryDark.withValues(alpha: 0.1)
                  : AppTheme.onPrimaryLight.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: CustomIconWidget(
              iconName: 'arrow_back',
              color:
                  isDarkMode ? AppTheme.primaryDark : AppTheme.onPrimaryLight,
              size: 24,
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Station Details',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: isDarkMode
                    ? AppTheme.textPrimaryDark
                    : AppTheme.onPrimaryLight,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              _stationData["stationId"] as String,
              style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                color: isDarkMode
                    ? AppTheme.textSecondaryDark
                    : AppTheme.onPrimaryLight.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
        actions: [
          GestureDetector(
            onTap: _shareReport,
            child: Container(
              margin: EdgeInsets.all(2.w),
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: isDarkMode
                    ? AppTheme.primaryDark.withValues(alpha: 0.1)
                    : AppTheme.onPrimaryLight.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomIconWidget(
                iconName: 'share',
                color:
                    isDarkMode ? AppTheme.primaryDark : AppTheme.onPrimaryLight,
                size: 20,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              // Toggle bookmark functionality
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Station bookmarked'),
                  backgroundColor: AppTheme.successLight,
                ),
              );
            },
            child: Container(
              margin: EdgeInsets.all(2.w),
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: isDarkMode
                    ? AppTheme.primaryDark.withValues(alpha: 0.1)
                    : AppTheme.onPrimaryLight.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomIconWidget(
                iconName: 'bookmark_border',
                color:
                    isDarkMode ? AppTheme.primaryDark : AppTheme.onPrimaryLight,
                size: 20,
              ),
            ),
          ),
          SizedBox(width: 2.w),
        ],
      ),
      body: _isLoading ? _buildLoadingState(isDarkMode) : _buildContent(),
      floatingActionButton: FloatingActionButton(
        onPressed: _showActionSheet,
        backgroundColor: AppTheme.secondaryLight,
        foregroundColor: AppTheme.onSecondaryLight,
        child: CustomIconWidget(
          iconName: 'more_vert',
          color: AppTheme.onSecondaryLight,
          size: 24,
        ),
      ),
    );
  }

  Widget _buildLoadingState(bool isDarkMode) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryLight),
          ),
          SizedBox(height: 2.h),
          Text(
            'Loading station data...',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: isDarkMode
                  ? AppTheme.textSecondaryDark
                  : AppTheme.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return RefreshIndicator(
      onRefresh: _refreshData,
      color: AppTheme.primaryLight,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 1.h),
            StationInfoCardWidget(stationData: _stationData),
            WaterLevelChartWidget(
              chartData: _chartData,
              onTimeRangeChanged: _onTimeRangeChanged,
              selectedTimeRange: _selectedTimeRange,
            ),
            CurrentStatusWidget(statusData: _statusData),
            HistoricalDataWidget(historicalData: _historicalData),
            SeasonalPatternsWidget(seasonalData: _seasonalData),
            RelatedAlertsWidget(alerts: _alerts),
            SizedBox(height: 10.h), // Space for FAB
          ],
        ),
      ),
    );
  }
}
