import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class AnalyticsTabBar extends StatelessWidget {
  final TabController tabController;
  final List<String> tabs;

  const AnalyticsTabBar({
    Key? key,
    required this.tabController,
    required this.tabs,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.shadowColor,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TabBar(
        controller: tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: AppTheme.lightTheme.primaryColor,
        ),
        labelColor: Colors.white,
        unselectedLabelColor: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
        labelStyle: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle:
            AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w400,
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        padding: EdgeInsets.all(1.w),
        tabs: tabs.map((tab) => _buildTab(tab)).toList(),
      ),
    );
  }

  Widget _buildTab(String title) {
    return Tab(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _getTabIcon(title),
            SizedBox(width: 2.w),
            Text(title),
          ],
        ),
      ),
    );
  }

  Widget _getTabIcon(String title) {
    String iconName;
    switch (title) {
      case 'Overview':
        iconName = 'dashboard';
        break;
      case 'Trends':
        iconName = 'trending_up';
        break;
      case 'Correlations':
        iconName = 'scatter_plot';
        break;
      case 'Forecasts':
        iconName = 'timeline';
        break;
      default:
        iconName = 'analytics';
    }

    return CustomIconWidget(
      iconName: iconName,
      size: 18,
      color: Colors.transparent, // Color will be handled by TabBar
    );
  }
}
