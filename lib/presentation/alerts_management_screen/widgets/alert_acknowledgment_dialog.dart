import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class AlertAcknowledgmentDialog extends StatefulWidget {
  final Map<String, dynamic> alert;
  final String action; // 'acknowledge' or 'resolve'
  final Function(String comment, String? estimatedTime) onConfirm;

  const AlertAcknowledgmentDialog({
    Key? key,
    required this.alert,
    required this.action,
    required this.onConfirm,
  }) : super(key: key);

  @override
  State<AlertAcknowledgmentDialog> createState() =>
      _AlertAcknowledgmentDialogState();
}

class _AlertAcknowledgmentDialogState extends State<AlertAcknowledgmentDialog> {
  final TextEditingController _commentController = TextEditingController();
  String? _selectedEstimatedTime;
  bool _isLoading = false;

  final List<String> _estimatedTimeOptions = [
    '1 hour',
    '4 hours',
    '8 hours',
    '1 day',
    '2 days',
    '1 week',
    'More than 1 week',
  ];

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: 80.h,
          maxWidth: 90.w,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAlertSummary(),
                    SizedBox(height: 3.h),
                    _buildCommentField(),
                    if (widget.action == 'acknowledge') ...[
                      SizedBox(height: 3.h),
                      _buildEstimatedTimeField(),
                    ],
                    SizedBox(height: 4.h),
                    _buildActionButtons(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.primary,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Row(
        children: [
          CustomIconWidget(
            iconName:
                widget.action == 'acknowledge' ? 'check_circle' : 'done_all',
            color: AppTheme.lightTheme.colorScheme.onPrimary,
            size: 24,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Text(
              widget.action == 'acknowledge'
                  ? 'Acknowledge Alert'
                  : 'Resolve Alert',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: CustomIconWidget(
              iconName: 'close',
              color: AppTheme.lightTheme.colorScheme.onPrimary,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertSummary() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Alert Summary',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 1.h),
          _buildSummaryRow('Station', widget.alert['stationName'] as String),
          _buildSummaryRow('Type', widget.alert['alertType'] as String),
          _buildSummaryRow('Severity', widget.alert['severity'] as String),
          _buildSummaryRow('Region', widget.alert['region'] as String),
          _buildSummaryRow('Water Level', '${widget.alert['waterLevel']} m'),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.5.h),
      child: Row(
        children: [
          SizedBox(
            width: 25.w,
            child: Text(
              '$label:',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.lightTheme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Comment *',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 1.h),
        TextFormField(
          controller: _commentController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: widget.action == 'acknowledge'
                ? 'Add acknowledgment notes and action plan...'
                : 'Describe the resolution steps taken...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Comment is required';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildEstimatedTimeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Estimated Resolution Time',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 1.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          decoration: BoxDecoration(
            border: Border.all(
              color: AppTheme.lightTheme.colorScheme.outline,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedEstimatedTime,
              hint: const Text('Select estimated time'),
              isExpanded: true,
              items: _estimatedTimeOptions.map((time) {
                return DropdownMenuItem<String>(
                  value: time,
                  child: Text(
                    time,
                    style: AppTheme.lightTheme.textTheme.bodyMedium,
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedEstimatedTime = value;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _isLoading ? null : () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 2.h),
            ),
            child: const Text('Cancel'),
          ),
        ),
        SizedBox(width: 4.w),
        Expanded(
          child: ElevatedButton(
            onPressed: _isLoading ? null : _handleConfirm,
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 2.h),
            ),
            child: _isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppTheme.lightTheme.colorScheme.onPrimary,
                      ),
                    ),
                  )
                : Text(
                    widget.action == 'acknowledge' ? 'Acknowledge' : 'Resolve'),
          ),
        ),
      ],
    );
  }

  void _handleConfirm() {
    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add a comment'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        widget.onConfirm(
            _commentController.text.trim(), _selectedEstimatedTime);
        Navigator.pop(context);
      }
    });
  }
}
