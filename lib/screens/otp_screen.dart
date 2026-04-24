import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../constants/app_strings.dart';
import '../providers/auth_provider.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String phone;
  final VoidCallback onBack;

  const OtpScreen({
    super.key,
    required this.phone,
    required this.onBack,
  });

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;
  bool _showResent = false;
  bool _isShaking = false;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      AppConstants.otpLength,
      (i) => TextEditingController(),
    );
    _focusNodes = List.generate(AppConstants.otpLength, (i) => FocusNode());

    // Auto-focus first field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes[0].requestFocus();
    });
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var focus in _focusNodes) {
      focus.dispose();
    }
    super.dispose();
  }

  void _handleOtpInput(int index, String value) {
    // Only accept digits
    if (value.isEmpty) {
      // Clear current field on backspace
      if (index > 0 && _controllers[index].text.isEmpty) {
        _focusNodes[index - 1].requestFocus();
      }
      return;
    }

    // Only keep last digit
    String digit = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digit.length > 1) {
      digit = digit[digit.length - 1];
    }

    _controllers[index].text = digit;

    // Move to next field
    if (digit.isNotEmpty && index < AppConstants.otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    }

    // Check if all fields are filled
    if (index == AppConstants.otpLength - 1 && digit.isNotEmpty) {
      _verifyOtp();
    }
  }

  Future<void> _verifyOtp() async {
    final code = _controllers.map((c) => c.text).join();

    if (code.length != AppConstants.otpLength) {
      _shakeAnimation();
      return;
    }

    final authNotifier = ref.read(authProvider.notifier);
    final success = await authNotifier.verifyOtp(code, widget.phone);

    if (!success) {
      _shakeAnimation();
      // Clear fields
      for (var controller in _controllers) {
        controller.clear();
      }
      _focusNodes[0].requestFocus();
    }
  }

  void _shakeAnimation() {
    setState(() => _isShaking = true);
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() => _isShaking = false);
      }
    });
  }

  void _resendCode() {
    setState(() => _showResent = true);
    // Clear fields
    for (var controller in _controllers) {
      controller.clear();
    }
    _focusNodes[0].requestFocus();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _showResent = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;
    final error = authState.error;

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
                  AppStrings.authVerificationCode,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),

                // Subtitle
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textTertiary,
                      height: 1.6,
                    ),
                    children: [
                      const TextSpan(text: AppStrings.authCodeSent),
                      TextSpan(
                        text: ' ${widget.phone}',
                        style: const TextStyle(color: AppColors.primary),
                      ),
                      const TextSpan(text: '.\n'),
                      const TextSpan(text: AppStrings.authEnter6Digits),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // OTP Input Fields
                AnimatedSlide(
                  offset: _isShaking
                      ? Offset(_isShaking ? -0.02 : 0.02, 0)
                      : Offset.zero,
                  duration: const Duration(milliseconds: 100),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    children: List.generate(
                      AppConstants.otpLength,
                      (index) => SizedBox(
                        width: 44,
                        height: 54,
                        child: TextField(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          onChanged: (value) => _handleOtpInput(index, value),
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          maxLength: 1,
                          decoration: InputDecoration(
                            counterText: '',
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: error != null
                                    ? AppColors.error
                                    : AppColors.surfaceSecondary,
                                width: 2,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: AppColors.surface,
                            contentPadding: EdgeInsets.zero,
                          ),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),

                // Error message
                if (error != null)
                  Text(
                    error,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 12,
                    ),
                  ),

                // Resent message
                if (_showResent)
                  const Text(
                    '✓ Code renvoyé !',
                    style: TextStyle(color: AppColors.success, fontSize: 12),
                  ),

                const SizedBox(height: 28),

                // Verify Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _verifyOtp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          _controllers.every((c) => c.text.isNotEmpty)
                          ? AppColors.primary
                          : AppColors.surfaceSecondary,
                      disabledBackgroundColor: AppColors.surfaceSecondary,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      AppStrings.authVerify,
                      style: TextStyle(
                        color: _controllers.every((c) => c.text.isNotEmpty)
                            ? AppColors.background
                            : AppColors.textTertiary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Links
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: isLoading ? null : widget.onBack,
                      child: const Text(
                        AppStrings.authChangeNumber,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.textTertiary,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: isLoading ? null : _resendCode,
                      child: const Text(
                        AppStrings.authResendCode,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
