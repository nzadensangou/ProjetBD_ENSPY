import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/call_model.dart';
import '../models/user_model.dart';
import '../utils/formatters.dart';
import 'user_avatar.dart';

/// Widget réutilisable pour une tuile d'appel
class CallTile extends StatelessWidget {
  final CallModel call;
  final UserModel? user;
  final VoidCallback? onTap;
  final VoidCallback? onCall;
  final bool isRecent;

  const CallTile({
    super.key,
    required this.call,
    this.user,
    this.onTap,
    this.onCall,
    this.isRecent = true,
  });

  @override
  Widget build(BuildContext context) {
    final isMissed = call.isMissed;
    final callIcon = isMissed ? '📵' : (call.isOutgoing ? '📞' : '📱');

    return Material(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.surfaceSecondary),
            ),
          ),
          child: Row(
            children: [
              // Call type icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isMissed ? AppColors.surface : AppColors.surface,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(callIcon, style: const TextStyle(fontSize: 18)),
                ),
              ),

              const SizedBox(width: 12),

              // Avatar
              if (user != null)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: UserAvatar(user: user!, size: 38),
                ),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name
                    Text(
                      user?.name ?? call.friendId,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isMissed
                            ? AppColors.error
                            : AppColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),

                    // Call details
                    Row(
                      children: [
                        Text(
                          call.typeDisplayName,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          '·',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          Formatters.formatDate(call.timestamp),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Duration and call button
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    call.formattedDuration,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (onCall != null)
                    GestureDetector(
                      onTap: onCall,
                      child: const Icon(
                        Icons.phone,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
