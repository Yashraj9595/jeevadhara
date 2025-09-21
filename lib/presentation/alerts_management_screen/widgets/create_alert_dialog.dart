import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CreateAlertDialog extends StatefulWidget {
  final Function(Map<String, dynamic>) onCreateAlert;

  const CreateAlertDialog({
    Key? key,
    required this.onCreateAlert,
  }) : super(key: key);

  @override
  State<CreateAlertDialog> createState() => _CreateAlertDialogState();
}

class _CreateAlertDialogState extends State<CreateAlertDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _stationNameController = TextEditingController();
  final TextEditingController _stationIdController = TextEditingController();
  final TextEditingController _waterLevelController = TextEditingController();
  final TextEditingController _thresholdController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _latitudeController = TextEditingController();
  final TextEditingController _longitudeController = TextEditingController();

  String _selectedSeverity = 'Medium';
  String _selectedAlertType = 'Water Level Drop';
  String _selectedRegion = 'North India';
  bool _isLoading = false;

  final List<String> _severityOptions = ['Critical', 'High', 'Medium', 'Low'];
  final List<String> _alertTypeOptions = [
    'Water Level Drop',
    'Critical Depletion',
    'Rapid Decline',
    'Threshold Breach',
    'System Malfunction',
  ];
  final List<String> _regionOptions = [
    'North India',
    'South India',
    'East India',
    'West India',
    'Central India',
    'Northeast India'
  ];

  @override
  void dispose() {
    _stationNameController.dispose();
    _stationIdController.dispose();
    _waterLevelController.dispose();
    _thresholdController.dispose();
    _descriptionController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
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
          maxHeight: 85.h,
          maxWidth: 90.w,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            Flexible(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(4.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStationFields(),
                      SizedBox(height: 3.h),
                      _buildAlertFields(),
                      SizedBox(height: 3.h),
                      _buildLocationFields(),
                      SizedBox(height: 3.h),
                      _buildDescriptionField(),
                      SizedBox(height: 4.h),
                      _buildActionButtons(),
                    ],
                  ),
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
            iconName: 'add_alert',
            color: AppTheme.lightTheme.colorScheme.onPrimary,
            size: 24,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Text(
              'Create New Alert',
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

  Widget _buildStationFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Station Information',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _stationNameController,
                decoration: const InputDecoration(
                  labelText: 'Station Name *',
                  hintText: 'Enter station name',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Station name is required';
                  }
                  return null;
                },
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: TextFormField(
                controller: _stationIdController,
                decoration: const InputDecoration(
                  labelText: 'Station ID *',
                  hintText: 'Enter station ID',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Station ID is required';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAlertFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Alert Details',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        Row(
          children: [
            Expanded(
              child: _buildDropdownField(
                'Severity *',
                _selectedSeverity,
                _severityOptions,
                (value) => setState(() => _selectedSeverity = value!),
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: _buildDropdownField(
                'Alert Type *',
                _selectedAlertType,
                _alertTypeOptions,
                (value) => setState(() => _selectedAlertType = value!),
              ),
            ),
          ],
        ),
        SizedBox(height: 2.h),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _waterLevelController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Current Water Level (m) *',
                  hintText: 'Enter water level',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Water level is required';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Enter valid number';
                  }
                  return null;
                },
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: TextFormField(
                controller: _thresholdController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Threshold (m) *',
                  hintText: 'Enter threshold',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Threshold is required';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Enter valid number';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        SizedBox(height: 2.h),
        _buildDropdownField(
          'Region *',
          _selectedRegion,
          _regionOptions,
          (value) => setState(() => _selectedRegion = value!),
        ),
      ],
    );
  }

  Widget _buildLocationFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Location Coordinates',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _latitudeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Latitude *',
                  hintText: 'Enter latitude',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Latitude is required';
                  }
                  final lat = double.tryParse(value);
                  if (lat == null || lat < -90 || lat > 90) {
                    return 'Enter valid latitude';
                  }
                  return null;
                },
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: TextFormField(
                controller: _longitudeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Longitude *',
                  hintText: 'Enter longitude',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Longitude is required';
                  }
                  final lng = double.tryParse(value);
                  if (lng == null || lng < -180 || lng > 180) {
                    return 'Enter valid longitude';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 1.h),
        TextFormField(
          controller: _descriptionController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Enter alert description and additional details...',
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField(
    String label,
    String value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 0.5.h),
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
              value: value,
              isExpanded: true,
              items: options.map((option) {
                return DropdownMenuItem<String>(
                  value: option,
                  child: Text(
                    option,
                    style: AppTheme.lightTheme.textTheme.bodyMedium,
                  ),
                );
              }).toList(),
              onChanged: onChanged,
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
            onPressed: _isLoading ? null : _handleCreateAlert,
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
                : const Text('Create Alert'),
          ),
        ),
      ],
    );
  }

  void _handleCreateAlert() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final alertData = {
      'id': DateTime.now().millisecondsSinceEpoch,
      'stationName': _stationNameController.text.trim(),
      'stationId': _stationIdController.text.trim(),
      'severity': _selectedSeverity,
      'alertType': _selectedAlertType,
      'region': _selectedRegion,
      'waterLevel': double.parse(_waterLevelController.text),
      'threshold': double.parse(_thresholdController.text),
      'latitude': double.parse(_latitudeController.text),
      'longitude': double.parse(_longitudeController.text),
      'description': _descriptionController.text.trim().isEmpty
          ? 'Manual alert created for ${_selectedAlertType.toLowerCase()}'
          : _descriptionController.text.trim(),
      'status': 'Active',
      'timestamp': DateTime.now(),
      'deviation': (double.parse(_thresholdController.text) -
              double.parse(_waterLevelController.text))
          .abs(),
      'expanded': false,
    };

    // Simulate API call
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        widget.onCreateAlert(alertData);
        Navigator.pop(context);
      }
    });
  }
}
