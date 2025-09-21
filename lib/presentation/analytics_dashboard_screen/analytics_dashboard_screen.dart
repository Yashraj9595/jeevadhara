import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/analytics_tab_bar.dart';
import './widgets/anomaly_detection_card.dart';
import './widgets/aquifer_recharge_card.dart';
import './widgets/date_range_selector.dart';
import './widgets/rainfall_correlation_card.dart';
import './widgets/region_selector.dart';
import './widgets/regional_comparison_card.dart';

class AnalyticsDashboardScreen extends StatefulWidget {
  const AnalyticsDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AnalyticsDashboardScreen> createState() =>
      _AnalyticsDashboardScreenState();
}

class _AnalyticsDashboardScreenState extends State<AnalyticsDashboardScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late TabController _bottomTabController;

  String _selectedRegion = 'All India';
  DateTimeRange _dateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 365)),
    end: DateTime.now(),
  );

  bool _isRefreshing = false;
  int _currentBottomIndex = 4; // Analytics tab index

  final List<String> _analyticsTabTitles = [
    'Overview',
    'Trends',
    'Correlations',
    'Forecasts',
  ];

  final List<String> _bottomNavItems = [
    'Dashboard',
    'Map',
    'Stations',
    'Alerts',
    'Analytics',
  ];

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: _analyticsTabTitles.length, vsync: this);
    _bottomTabController =
        TabController(length: _bottomNavItems.length, vsync: this);
    _bottomTabController.index = _currentBottomIndex;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _bottomTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _handleRefresh,
          color: AppTheme.lightTheme.primaryColor,
          child: Column(
            children: [
              _buildStickyHeader(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildOverviewTab(),
                    _buildTrendsTab(),
                    _buildCorrelationsTab(),
                    _buildForecastsTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'Analytics Dashboard',
        style: AppTheme.lightTheme.appBarTheme.titleTextStyle,
      ),
      backgroundColor: AppTheme.lightTheme.appBarTheme.backgroundColor,
      foregroundColor: AppTheme.lightTheme.appBarTheme.foregroundColor,
      elevation: AppTheme.lightTheme.appBarTheme.elevation,
      actions: [
        IconButton(
          onPressed: _showExportOptions,
          icon: CustomIconWidget(
            iconName: 'file_download',
            color: AppTheme.lightTheme.appBarTheme.foregroundColor!,
            size: 24,
          ),
          tooltip: 'Export Reports',
        ),
        IconButton(
          onPressed: _showSettingsMenu,
          icon: CustomIconWidget(
            iconName: 'settings',
            color: AppTheme.lightTheme.appBarTheme.foregroundColor!,
            size: 24,
          ),
          tooltip: 'Settings',
        ),
      ],
    );
  }

  Widget _buildStickyHeader() {
    return Container(
      color: AppTheme.lightTheme.scaffoldBackgroundColor,
      child: Column(
        children: [
          DateRangeSelector(
            dateRange: _dateRange,
            onDateRangeChanged: (DateTimeRange newRange) {
              setState(() {
                _dateRange = newRange;
              });
            },
          ),
          RegionSelector(
            selectedRegion: _selectedRegion,
            onRegionChanged: (String newRegion) {
              setState(() {
                _selectedRegion = newRegion;
              });
            },
          ),
          SizedBox(height: 1.h),
          AnalyticsTabBar(
            tabController: _tabController,
            tabs: _analyticsTabTitles,
          ),
          SizedBox(height: 1.h),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          AquiferRechargeCard(
            selectedRegion: _selectedRegion,
            dateRange: _dateRange,
            onExport: () => _exportData('aquifer_recharge'),
          ),
          RegionalComparisonCard(
            selectedRegion: _selectedRegion,
            dateRange: _dateRange,
            onExport: () => _exportData('regional_comparison'),
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildTrendsTab() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          AquiferRechargeCard(
            selectedRegion: _selectedRegion,
            dateRange: _dateRange,
            onExport: () => _exportData('trends_recharge'),
          ),
          AnomalyDetectionCard(
            selectedRegion: _selectedRegion,
            dateRange: _dateRange,
            onExport: () => _exportData('anomaly_detection'),
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildCorrelationsTab() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          RainfallCorrelationCard(
            selectedRegion: _selectedRegion,
            dateRange: _dateRange,
            onExport: () => _exportData('rainfall_correlation'),
          ),
          RegionalComparisonCard(
            selectedRegion: _selectedRegion,
            dateRange: _dateRange,
            onExport: () => _exportData('correlation_comparison'),
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildForecastsTab() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          _buildForecastCard(),
          AnomalyDetectionCard(
            selectedRegion: _selectedRegion,
            dateRange: _dateRange,
            onExport: () => _exportData('forecast_anomalies'),
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildForecastCard() {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Water Level Forecasting',
                        style:
                            AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        'AI-powered predictions for next 30 days',
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                CustomIconWidget(
                  iconName: 'timeline',
                  color: AppTheme.lightTheme.primaryColor,
                  size: 32,
                ),
              ],
            ),
            SizedBox(height: 3.h),
            Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface
                    .withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  CustomIconWidget(
                    iconName: 'psychology',
                    color: AppTheme.lightTheme.primaryColor,
                    size: 48,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Advanced Forecasting Coming Soon',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    'Our ML models are being trained with historical DWLR data to provide accurate water level predictions.',
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _currentBottomIndex,
      type: BottomNavigationBarType.fixed,
      backgroundColor:
          AppTheme.lightTheme.bottomNavigationBarTheme.backgroundColor,
      selectedItemColor:
          AppTheme.lightTheme.bottomNavigationBarTheme.selectedItemColor,
      unselectedItemColor:
          AppTheme.lightTheme.bottomNavigationBarTheme.unselectedItemColor,
      selectedLabelStyle:
          AppTheme.lightTheme.bottomNavigationBarTheme.selectedLabelStyle,
      unselectedLabelStyle:
          AppTheme.lightTheme.bottomNavigationBarTheme.unselectedLabelStyle,
      onTap: _onBottomNavTap,
      items: [
        BottomNavigationBarItem(
          icon: CustomIconWidget(
            iconName: 'dashboard',
            color: _currentBottomIndex == 0
                ? AppTheme
                    .lightTheme.bottomNavigationBarTheme.selectedItemColor!
                : AppTheme
                    .lightTheme.bottomNavigationBarTheme.unselectedItemColor!,
            size: 24,
          ),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: CustomIconWidget(
            iconName: 'map',
            color: _currentBottomIndex == 1
                ? AppTheme
                    .lightTheme.bottomNavigationBarTheme.selectedItemColor!
                : AppTheme
                    .lightTheme.bottomNavigationBarTheme.unselectedItemColor!,
            size: 24,
          ),
          label: 'Map',
        ),
        BottomNavigationBarItem(
          icon: CustomIconWidget(
            iconName: 'location_on',
            color: _currentBottomIndex == 2
                ? AppTheme
                    .lightTheme.bottomNavigationBarTheme.selectedItemColor!
                : AppTheme
                    .lightTheme.bottomNavigationBarTheme.unselectedItemColor!,
            size: 24,
          ),
          label: 'Stations',
        ),
        BottomNavigationBarItem(
          icon: CustomIconWidget(
            iconName: 'notifications',
            color: _currentBottomIndex == 3
                ? AppTheme
                    .lightTheme.bottomNavigationBarTheme.selectedItemColor!
                : AppTheme
                    .lightTheme.bottomNavigationBarTheme.unselectedItemColor!,
            size: 24,
          ),
          label: 'Alerts',
        ),
        BottomNavigationBarItem(
          icon: CustomIconWidget(
            iconName: 'analytics',
            color: _currentBottomIndex == 4
                ? AppTheme
                    .lightTheme.bottomNavigationBarTheme.selectedItemColor!
                : AppTheme
                    .lightTheme.bottomNavigationBarTheme.unselectedItemColor!,
            size: 24,
          ),
          label: 'Analytics',
        ),
      ],
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton.extended(
      onPressed: _generateReport,
      backgroundColor:
          AppTheme.lightTheme.floatingActionButtonTheme.backgroundColor,
      foregroundColor:
          AppTheme.lightTheme.floatingActionButtonTheme.foregroundColor,
      icon: CustomIconWidget(
        iconName: 'assessment',
        color: AppTheme.lightTheme.floatingActionButtonTheme.foregroundColor!,
        size: 24,
      ),
      label: Text(
        'Generate Report',
        style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
          color: AppTheme.lightTheme.floatingActionButtonTheme.foregroundColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Future<void> _handleRefresh() async {
    setState(() {
      _isRefreshing = true;
    });

    // Simulate refresh delay
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isRefreshing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Analytics data refreshed successfully'),
        backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _onBottomNavTap(int index) {
    if (index == _currentBottomIndex) return;

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/dashboard-screen');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/interactive-map-screen');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/station-detail-screen');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/alerts-management-screen');
        break;
      case 4:
        // Already on analytics screen
        break;
    }
  }

  void _exportData(String dataType) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Exporting $dataType data...'),
        backgroundColor: AppTheme.lightTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'View',
          textColor: Colors.white,
          onPressed: () {
            // Handle view exported data
          },
        ),
      ),
    );
  }

  void _generateReport() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildReportBottomSheet(),
    );
  }

  Widget _buildReportBottomSheet() {
    return Container(
      height: 60.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            width: 12.w,
            height: 0.5.h,
            margin: EdgeInsets.symmetric(vertical: 2.h),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.dividerColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Text(
              'Generate Analytics Report',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(height: 3.h),
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              children: [
                _buildReportOption(
                  'Comprehensive Report',
                  'Complete analytics with all charts and metrics',
                  'assessment',
                  () => _createReport('comprehensive'),
                ),
                _buildReportOption(
                  'Trend Analysis',
                  'Focus on water level trends and patterns',
                  'trending_up',
                  () => _createReport('trends'),
                ),
                _buildReportOption(
                  'Regional Comparison',
                  'Compare water levels across regions',
                  'compare',
                  () => _createReport('regional'),
                ),
                _buildReportOption(
                  'Anomaly Summary',
                  'ML-detected anomalies and alerts',
                  'warning',
                  () => _createReport('anomalies'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportOption(
      String title, String description, String iconName, VoidCallback onTap) {
    return Card(
      margin: EdgeInsets.only(bottom: 2.h),
      child: ListTile(
        leading: Container(
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: CustomIconWidget(
            iconName: iconName,
            color: AppTheme.lightTheme.primaryColor,
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          description,
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: CustomIconWidget(
          iconName: 'arrow_forward_ios',
          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }

  void _createReport(String reportType) {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Generating $reportType report...'),
        backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showExportOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: CustomIconWidget(
                iconName: 'picture_as_pdf',
                color: Colors.red,
                size: 24,
              ),
              title: Text('Export as PDF'),
              onTap: () {
                Navigator.pop(context);
                _exportData('pdf');
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'table_chart',
                color: Colors.green,
                size: 24,
              ),
              title: Text('Export as CSV'),
              onTap: () {
                Navigator.pop(context);
                _exportData('csv');
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'share',
                color: AppTheme.lightTheme.primaryColor,
                size: 24,
              ),
              title: Text('Share Report'),
              onTap: () {
                Navigator.pop(context);
                _exportData('share');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSettingsMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: CustomIconWidget(
                iconName: 'refresh',
                color: AppTheme.lightTheme.primaryColor,
                size: 24,
              ),
              title: Text('Auto-refresh Settings'),
              onTap: () {
                Navigator.pop(context);
                // Handle auto-refresh settings
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'notifications',
                color: AppTheme.lightTheme.colorScheme.secondary,
                size: 24,
              ),
              title: Text('Alert Preferences'),
              onTap: () {
                Navigator.pop(context);
                // Handle alert preferences
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'palette',
                color: Colors.purple,
                size: 24,
              ),
              title: Text('Chart Themes'),
              onTap: () {
                Navigator.pop(context);
                // Handle chart themes
              },
            ),
          ],
        ),
      ),
    );
  }
}
