import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class FilterBottomSheetWidget extends StatefulWidget {
  final Map<String, dynamic> currentFilters;
  final Function(Map<String, dynamic>) onFiltersApplied;

  const FilterBottomSheetWidget({
    super.key,
    required this.currentFilters,
    required this.onFiltersApplied,
  });

  @override
  State<FilterBottomSheetWidget> createState() =>
      _FilterBottomSheetWidgetState();
}

class _FilterBottomSheetWidgetState extends State<FilterBottomSheetWidget> {
  late Map<String, dynamic> _filters;

  final List<String> _states = [
    'All States',
    'Andhra Pradesh',
    'Assam',
    'Bihar',
    'Gujarat',
    'Haryana',
    'Karnataka',
    'Kerala',
    'Maharashtra',
    'Punjab',
    'Rajasthan',
    'Tamil Nadu',
    'Uttar Pradesh',
    'West Bengal'
  ];

  final List<String> _districts = [
    'All Districts',
    'Ahmedabad',
    'Bangalore',
    'Chennai',
    'Delhi',
    'Hyderabad',
    'Jaipur',
    'Kolkata',
    'Mumbai',
    'Pune'
  ];

  final List<String> _statuses = ['All Status', 'Normal', 'Watch', 'Critical'];
  final List<String> _timeRanges = [
    'Last 24 Hours',
    'Last Week',
    'Last Month',
    'Last 3 Months'
  ];

  @override
  void initState() {
    super.initState();
    _filters = Map<String, dynamic>.from(widget.currentFilters);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 12.w,
            height: 0.5.h,
            margin: EdgeInsets.only(top: 2.h),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant
                  .withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                Text(
                  'Filter Stations',
                  style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _resetFilters,
                  child: Text('Reset'),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFilterSection(
                    title: 'State',
                    items: _states,
                    selectedValue: _filters['state'] ?? 'All States',
                    onChanged: (value) =>
                        setState(() => _filters['state'] = value),
                  ),
                  SizedBox(height: 3.h),

                  _buildFilterSection(
                    title: 'District',
                    items: _districts,
                    selectedValue: _filters['district'] ?? 'All Districts',
                    onChanged: (value) =>
                        setState(() => _filters['district'] = value),
                  ),
                  SizedBox(height: 3.h),

                  _buildFilterSection(
                    title: 'Status',
                    items: _statuses,
                    selectedValue: _filters['status'] ?? 'All Status',
                    onChanged: (value) =>
                        setState(() => _filters['status'] = value),
                  ),
                  SizedBox(height: 3.h),

                  _buildFilterSection(
                    title: 'Time Range',
                    items: _timeRanges,
                    selectedValue: _filters['timeRange'] ?? 'Last 24 Hours',
                    onChanged: (value) =>
                        setState(() => _filters['timeRange'] = value),
                  ),
                  SizedBox(height: 3.h),

                  // Real-time toggle
                  Row(
                    children: [
                      Text(
                        'Show Real-time Only',
                        style: AppTheme.lightTheme.textTheme.titleMedium,
                      ),
                      const Spacer(),
                      Switch(
                        value: _filters['realTimeOnly'] ?? false,
                        onChanged: (value) =>
                            setState(() => _filters['realTimeOnly'] = value),
                      ),
                    ],
                  ),
                  SizedBox(height: 5.h),
                ],
              ),
            ),
          ),

          // Apply button
          Container(
            padding: EdgeInsets.all(4.w),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  widget.onFiltersApplied(_filters);
                  Navigator.pop(context);
                },
                child: Text('Apply Filters'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection({
    required String title,
    required List<String> items,
    required String selectedValue,
    required Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 1.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
          decoration: BoxDecoration(
            border: Border.all(
              color: AppTheme.lightTheme.colorScheme.outline,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedValue,
              isExpanded: true,
              items: items.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: AppTheme.lightTheme.textTheme.bodyMedium,
                  ),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  onChanged(newValue);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  void _resetFilters() {
    setState(() {
      _filters = {
        'state': 'All States',
        'district': 'All Districts',
        'status': 'All Status',
        'timeRange': 'Last 24 Hours',
        'realTimeOnly': false,
      };
    });
  }
}
