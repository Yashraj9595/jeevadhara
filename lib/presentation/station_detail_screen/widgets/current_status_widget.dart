import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CurrentStatusWidget extends StatelessWidget {
  final Map<String, dynamic> statusData;

  const CurrentStatusWidget({
    Key? key,
    required this.statusData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final double currentLevel = statusData["currentLevel"] as double;
    final double previousLevel = statusData["previousLevel"] as double;
    final double change = currentLevel - previousLevel;
    final bool isIncreasing = change > 0;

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
            'Current Status',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              color: isDarkMode
                  ? AppTheme.textPrimaryDark
                  : AppTheme.textPrimaryLight,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 3.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                children: [
                  Text(
                    '${currentLevel.toStringAsFixed(1)}',
                    style:
                        AppTheme.lightTheme.textTheme.displayMedium?.copyWith(
                      color: isDarkMode
                          ? AppTheme.textPrimaryDark
                          : AppTheme.textPrimaryLight,
                      fontWeight: FontWeight.w700,
                      fontSize: 48.sp,
                    ),
                  ),
                  Text(
                    'meters',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      color: isDarkMode
                          ? AppTheme.textSecondaryDark
                          : AppTheme.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: isIncreasing
                      ? AppTheme.successLight.withValues(alpha: 0.1)
                      : AppTheme.errorLight.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isIncreasing
                        ? AppTheme.successLight
                        : AppTheme.errorLight,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomIconWidget(
                      iconName: isIncreasing ? 'trending_up' : 'trending_down',
                      color: isIncreasing
                          ? AppTheme.successLight
                          : AppTheme.errorLight,
                      size: 16,
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      '${change > 0 ? '+' : ''}${change.toStringAsFixed(2)}m',
                      style:
                          AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                        color: isIncreasing
                            ? AppTheme.successLight
                            : AppTheme.errorLight,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          Row(
            children: [
              Expanded(
                child: _buildStatusItem(
                  'Status',
                  statusData["status"] as String,
                  _getStatusColor(statusData["status"] as String),
                  isDarkMode,
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: _buildStatusItem(
                  'Quality',
                  statusData["quality"] as String,
                  _getQualityColor(statusData["quality"] as String),
                  isDarkMode,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: _buildStatusItem(
                  'Trend (7D)',
                  statusData["weeklyTrend"] as String,
                  _getTrendColor(statusData["weeklyTrend"] as String),
                  isDarkMode,
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: _buildStatusItem(
                  'Reliability',
                  '${statusData["reliability"]}%',
                  _getReliabilityColor(statusData["reliability"] as int),
                  isDarkMode,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusItem(
      String label, String value, Color valueColor, bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
            color: isDarkMode
                ? AppTheme.textSecondaryDark
                : AppTheme.textSecondaryLight,
          ),
        ),
        SizedBox(height: 0.5.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
          decoration: BoxDecoration(
            color: valueColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: valueColor,
              width: 1,
            ),
          ),
          child: Text(
            value,
            style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'normal':
        return AppTheme.successLight;
      case 'low':
        return AppTheme.warningLight;
      case 'critical':
        return AppTheme.errorLight;
      case 'high':
        return AppTheme.primaryLight;
      default:
        return AppTheme.textSecondaryLight;
    }
  }

  Color _getQualityColor(String quality) {
    switch (quality.toLowerCase()) {
      case 'excellent':
        return AppTheme.successLight;
      case 'good':
        return AppTheme.primaryLight;
      case 'fair':
        return AppTheme.warningLight;
      case 'poor':
        return AppTheme.errorLight;
      default:
        return AppTheme.textSecondaryLight;
    }
  }

  Color _getTrendColor(String trend) {
    switch (trend.toLowerCase()) {
      case 'rising':
        return AppTheme.successLight;
      case 'stable':
        return AppTheme.primaryLight;
      case 'declining':
        return AppTheme.warningLight;
      case 'falling':
        return AppTheme.errorLight;
      default:
        return AppTheme.textSecondaryLight;
    }
  }

  Color _getReliabilityColor(int reliability) {
    if (reliability >= 90) {
      return AppTheme.successLight;
    } else if (reliability >= 70) {
      return AppTheme.primaryLight;
    } else if (reliability >= 50) {
      return AppTheme.warningLight;
    } else {
      return AppTheme.errorLight;
    }
  }
}
