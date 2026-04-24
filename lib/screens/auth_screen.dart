import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../constants/app_strings.dart';
import '../providers/auth_provider.dart';
import 'otp_screen.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  late TextEditingController _phoneController;
  bool _showOtp = false;
  String _phone = "";

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _handlePhoneSubmit(AuthNotifier authNotifier) {
    final digits = _phoneController.text;

    if (!authNotifier.validatePhone(digits)) {
      return; // Error is shown in UI
    }

    _phone = AppConstants.countryPrefix + digits;
    authNotifier.sendOtp(_phone);
    setState(() => _showOtp = true);
  }

  @override
  Widget build(BuildContext context) {
    final authNotifier = ref.read(authProvider.notifier);
    final authState = ref.watch(authProvider);

    if (_showOtp) {
      return OtpScreen(
        phone: _phone,
        onBack: () {
          _phoneController.clear();
          setState(() => _showOtp = false);
          authNotifier.resetState();
        },
      );
    }

    return _PhoneScreen(
      controller: _phoneController,
      isLoading: authState.isLoading,
      authNotifier: authNotifier,
      onSubmit: () => _handlePhoneSubmit(authNotifier),
    );
  }
}

class _PhoneScreen extends StatefulWidget {
  final TextEditingController controller;
  final bool isLoading;
  final AuthNotifier authNotifier;
  final VoidCallback onSubmit;

  const _PhoneScreen({
    Key? key,
    required this.controller,
    required this.isLoading,
    required this.authNotifier,
    required this.onSubmit,
  }) : super(key: key);

  @override
  State<_PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<_PhoneScreen> {
  String _error = "";

  void _handlePhoneChange(String value) {
    // Only digits, max 9
    String digits = value.replaceAll(RegExp(r'[^0-9]'), '').substring(0, 9);
    widget.controller.text = digits;
    widget.controller.selection = TextSelection.fromPosition(
      TextPosition(offset: digits.length),
    );

    // Clear error on change
    setState(() => _error = "");
  }

  void _handleSubmit(AuthNotifier authNotifier) {
    final digits = widget.controller.text;
    final regex = RegExp(AppConstants.phoneRegex);

    if (!regex.hasMatch(digits)) {
      setState(() => _error = AppStrings.authInvalidNumber);
      return;
    }

    widget.onSubmit();
  }

  @override
  Widget build(BuildContext context) {
    final isValid = RegExp(
      AppConstants.phoneRegex,
    ).hasMatch(widget.controller.text);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: SizedBox(
            height: MediaQuery.of(context).size.height,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo
                const Text(AppStrings.appEmoji, style: TextStyle(fontSize: 48)),
                const SizedBox(height: 8),

                // App name
                const Text(
                  AppStrings.appName,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 6),

                // Tagline
                const Text(
                  AppStrings.appTagline,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 40),

                // Title
                const Text(
                  AppStrings.authYourNumber,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),

                // Subtitle
                const Text(
                  AppStrings.authEnterCameroonNumber,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 24),

                // Phone input row
                Row(
                  children: [
                    // Country prefix
                    Text(
                      AppConstants.countryPrefix,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Input field
                    Expanded(
                      child: TextField(
                        controller: widget.controller,
                        onChanged: _handlePhoneChange,
                        onSubmitted: (_) =>
                            isValid ? _handleSubmit(widget.authNotifier) : null,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: "6XXXXXXXX",
                          hintStyle: const TextStyle(
                            color: AppColors.textTertiary,
                          ),
                          border: InputBorder.none,
                          enabledBorder: const UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColors.surfaceSecondary,
                              width: 2,
                            ),
                          ),
                          focusedBorder: const UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColors.primary,
                              width: 2,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 8,
                          ),
                        ),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ],
                ),

                // Error message
                if (_error.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      _error,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontSize: 12,
                      ),
                    ),
                  ),

                const SizedBox(height: 28),

                // Submit button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: widget.isLoading
                        ? null
                        : () => _handleSubmit(widget.authNotifier),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isValid
                          ? AppColors.primary
                          : AppColors.surfaceSecondary,
                      disabledBackgroundColor: AppColors.surfaceSecondary,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      AppStrings.authContinue,
                      style: TextStyle(
                        color: isValid
                            ? AppColors.background
                            : AppColors.textTertiary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
