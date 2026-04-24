import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/user_model.dart';

/// Widget réutilisable pour l'avatar d'un utilisateur
class UserAvatar extends StatelessWidget {
  final UserModel user;
  final double size;
  final bool showOnlineIndicator;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;

  const UserAvatar({
    Key? key,
    required this.user,
    this.size = 42,
    this.showOnlineIndicator = false,
    this.onTap,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final color = _getAvatarColor(user.id);
    final fontSize = size > 50 ? 20 : (size > 30 ? 14 : 10);

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: padding ?? EdgeInsets.zero,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Avatar background
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
              child: user.photo != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(size / 2),
                      child: Image.network(
                        user.photo!,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, err, stack) => Center(
                          child: Text(
                            user.avatar,
                            style: TextStyle(
                              fontSize: fontSize.toDouble(),
                              fontWeight: FontWeight.bold,
                              color: AppColors.background,
                            ),
                          ),
                        ),
                      ),
                    )
                  : Center(
                      child: Text(
                        user.avatar,
                        style: TextStyle(
                          fontSize: fontSize.toDouble(),
                          fontWeight: FontWeight.bold,
                          color: AppColors.background,
                        ),
                      ),
                    ),
            ),

            // Online indicator
            if (showOnlineIndicator)
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: size * 0.3,
                  height: size * 0.3,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: user.online
                        ? AppColors.success
                        : AppColors.textTertiary,
                    border: Border.all(color: AppColors.background, width: 2),
                  ),
                ),
              ),
          ],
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
