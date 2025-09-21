import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/biometric_auth_widget.dart';
import './widgets/login_form_widget.dart';
import './widgets/login_header_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  bool _isLoading = false;
  bool _keyboardVisible = false;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // Mock credentials for different user roles
  final Map<String, Map<String, String>> _mockCredentials = {
    'admin@cgwb.gov.in': {
      'password': 'Admin@123',
      'role': 'Admin',
      'name': 'Dr. Rajesh Kumar',
      'loadingMessage': 'Loading Administrative Dashboard...'
    },
    'researcher@nic.in': {
      'password': 'Research@456',
      'role': 'Researcher',
      'name': 'Dr. Priya Sharma',
      'loadingMessage': 'Preparing Analytics Dashboard...'
    },
    'policy@gov.in': {
      'password': 'Policy@789',
      'role': 'Policymaker',
      'name': 'Shri Anil Verma',
      'loadingMessage': 'Loading Policy Dashboard...'
    },
    'field@cgwb.gov.in': {
      'password': 'Field@101',
      'role': 'Field Officer',
      'name': 'Smt. Meera Patel',
      'loadingMessage': 'Checking Station Permissions...'
    },
  };

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _fadeController.forward();

    // Listen to keyboard visibility
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final mediaQuery = MediaQuery.of(context);
      setState(() {
        _keyboardVisible = mediaQuery.viewInsets.bottom > 0;
      });
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin(String email, String password) async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 1500));

      // Check mock credentials
      if (_mockCredentials.containsKey(email.toLowerCase())) {
        final userCredentials = _mockCredentials[email.toLowerCase()]!;

        if (userCredentials['password'] == password) {
          // Success - trigger haptic feedback
          HapticFeedback.lightImpact();

          // Show role-specific loading message
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(userCredentials['loadingMessage']!),
                backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
                duration: const Duration(seconds: 2),
              ),
            );
          }

          // Navigate to dashboard after brief delay
          await Future.delayed(const Duration(milliseconds: 800));

          if (mounted) {
            Navigator.pushReplacementNamed(context, '/dashboard-screen');
          }
        } else {
          _showErrorMessage('Invalid password. Please check your credentials.');
        }
      } else {
        _showErrorMessage(
            'Account not found. Please contact your administrator.');
      }
    } catch (e) {
      _showErrorMessage(
          'Network error. Please check your connection and try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showErrorMessage(String message) {
    HapticFeedback.heavyImpact();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppTheme.lightTheme.colorScheme.error,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Dismiss',
            textColor: AppTheme.lightTheme.colorScheme.onError,
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            },
          ),
        ),
      );
    }
  }

  void _handleBiometricSuccess() {
    // Simulate successful biometric authentication
    HapticFeedback.lightImpact();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Biometric authentication successful'),
        backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
        duration: const Duration(seconds: 2),
      ),
    );

    // Navigate to dashboard
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/dashboard-screen');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            // Header Section
            if (!_keyboardVisible) const LoginHeaderWidget(),

            // Form Section
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  child: Column(
                    children: [
                      SizedBox(height: _keyboardVisible ? 4.h : 6.h),

                      // Welcome Text
                      if (!_keyboardVisible) ...[
                        Text(
                          'Welcome Back',
                          style: AppTheme.lightTheme.textTheme.headlineSmall
                              ?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          'Sign in to access groundwater monitoring dashboard',
                          style: AppTheme.lightTheme.textTheme.bodyMedium
                              ?.copyWith(
                            color: AppTheme
                                .lightTheme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w400,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 4.h),
                      ],

                      // Login Form
                      LoginFormWidget(
                        onLogin: _handleLogin,
                        isLoading: _isLoading,
                      ),

                      // Biometric Authentication
                      BiometricAuthWidget(
                        onBiometricSuccess: _handleBiometricSuccess,
                        isEnabled: !_isLoading,
                      ),

                      SizedBox(height: 4.h),

                      // Demo Credentials Info
                      if (!_keyboardVisible && !_isLoading) ...[
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(4.w),
                          decoration: BoxDecoration(
                            color: AppTheme.lightTheme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(3.w),
                            border: Border.all(
                              color: AppTheme.lightTheme.colorScheme.outline
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CustomIconWidget(
                                    iconName: 'info',
                                    color:
                                        AppTheme.lightTheme.colorScheme.primary,
                                    size: 4.w,
                                  ),
                                  SizedBox(width: 2.w),
                                  Text(
                                    'Demo Access',
                                    style: AppTheme
                                        .lightTheme.textTheme.titleSmall
                                        ?.copyWith(
                                      color: AppTheme
                                          .lightTheme.colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 1.h),
                              Text(
                                'Use any of the demo accounts:\n• admin@cgwb.gov.in / Admin@123\n• researcher@nic.in / Research@456\n• policy@gov.in / Policy@789\n• field@cgwb.gov.in / Field@101',
                                style: AppTheme.lightTheme.textTheme.bodySmall
                                    ?.copyWith(
                                  color: AppTheme
                                      .lightTheme.colorScheme.onSurfaceVariant,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 4.h),
                      ],

                      // Footer
                      if (!_keyboardVisible) ...[
                        Text(
                          '© 2024 Central Ground Water Board\nGovernment of India',
                          style:
                              AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                            color: AppTheme
                                .lightTheme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w400,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 2.h),
                      ],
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
}
