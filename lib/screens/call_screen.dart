import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../models/user_model.dart';
import '../providers/call_provider.dart';

class CallScreen extends ConsumerStatefulWidget {
  final UserModel friend;

  const CallScreen({
    super.key,
    required this.friend,
  });

  @override
  ConsumerState<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends ConsumerState<CallScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(callProvider.notifier).startOutgoingCall(widget.friend);
      _startTimer();
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final currentSeconds = ref.read(callProvider).callElapsedSeconds;
      ref.read(callProvider.notifier).updateCallTimer(currentSeconds + 1);
    });
  }

  void _hangup() {
    _timer?.cancel();
    ref.read(callProvider.notifier).endCall('outgoing');
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formattedTime = ref.watch(formattedCallTimeProvider);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SizedBox.expand(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0A1A0A), AppColors.background],
              ),
            ),
            child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Top section
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Avatar with pulse animation
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Pulse rings
                        SizedBox(
                          width: 146,
                          height: 146,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _getAvatarColor(widget.friend.id)
                                    .withValues(alpha: 0.3),
                                width: 2,
                              ),
                            ),
                            child: const SizedBox.shrink(),
                          ),
                        ),
                        SizedBox(
                          width: 182,
                          height: 182,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _getAvatarColor(widget.friend.id)
                                    .withValues(alpha: 0.15),
                                width: 2,
                              ),
                            ),
                            child: const SizedBox.shrink(),
                          ),
                        ),

                        // Avatar
                        CircleAvatar(
                          radius: 55,
                          backgroundColor:
                              _getAvatarColor(widget.friend.id),
                          child: Text(
                            widget.friend.avatar,
                            style: const TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                              color: AppColors.background,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Name
                    Text(
                      widget.friend.name,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Status
                    const Text(
                      AppStrings.callAudioInProgress,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textTertiary,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),

              // Timer
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  formattedTime,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    letterSpacing: 4,
                    fontFeatures: [
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ),

              // Bottom section - Hangup button
              Padding(
                padding: const EdgeInsets.only(bottom: 70),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _hangup,
                      onTapDown: (_) {
                        // Scale animation on tap down
                        setState(() {});
                      },
                      onTapUp: (_) {
                        // Scale animation on tap up
                        setState(() {});
                      },
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.error.withValues(alpha: 0.4),
                              blurRadius: 24,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            '📞',
                            style: TextStyle(fontSize: 30),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      AppStrings.callHangup,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }

  Color _getAvatarColor(String id) {
    const colors = [
      Color(0xFF00FF99),
      Color(0xFFFF6B6B),
      Color(0xFFFFD93D),
      Color(0xFF6C63FF),
      Color(0xFFFF9F43),
      Color(0xFF48DBFB),
    ];
    return colors[id.hashCode % colors.length];
  }
}
