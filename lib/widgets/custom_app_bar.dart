import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Widget réutilisable pour une AppBar personnalisée
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final VoidCallback? onBackPressed;
  final bool showBackButton;
  final Widget? leading;
  final PreferredSizeWidget? bottom;
  final double elevation;

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.onBackPressed,
    this.showBackButton = true,
    this.leading,
    this.bottom,
    this.elevation = 0,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
      leading: showBackButton
          ? leading ??
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppColors.primary),
                  onPressed: onBackPressed ?? () => Navigator.of(context).pop(),
                )
          : null,
      actions: actions,
      backgroundColor: AppColors.surface,
      elevation: elevation,
      centerTitle: false,
      bottom: bottom,
    );
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));
}

/// AppBar spéciale pour le chat
class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String userName;
  final bool isOnline;
  final VoidCallback? onBackPressed;
  final VoidCallback? onCallPressed;
  final String? userStatus;

  const ChatAppBar({
    super.key,
    required this.userName,
    this.isOnline = false,
    this.onBackPressed,
    this.onCallPressed,
    this.userStatus,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            userName,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          Text(
            userStatus ?? (isOnline ? 'En ligne' : 'Hors ligne'),
            style: TextStyle(
              fontSize: 11,
              color: isOnline ? AppColors.success : AppColors.textTertiary,
            ),
          ),
        ],
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.primary),
        onPressed: onBackPressed ?? () => Navigator.of(context).pop(),
      ),
      actions: [
        if (onCallPressed != null)
          IconButton(
            icon: const Icon(Icons.phone, color: AppColors.primary),
            onPressed: onCallPressed,
            tooltip: 'Appel audio',
          ),
      ],
      backgroundColor: AppColors.surface,
      elevation: 0,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// AppBar spéciale pour les settings
class SettingsAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onBackPressed;
  final VoidCallback? onSavePressed;
  final bool isEditing;

  const SettingsAppBar({
    super.key,
    this.onBackPressed,
    this.onSavePressed,
    this.isEditing = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text(
        'Paramètres',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.primary),
        onPressed: onBackPressed ?? () => Navigator.of(context).pop(),
      ),
      actions: [
        if (isEditing && onSavePressed != null)
          Padding(
            padding: const EdgeInsets.all(8),
            child: ElevatedButton(
              onPressed: onSavePressed,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                backgroundColor: AppColors.primary,
              ),
              child: const Text(
                'Sauvegarder',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
      ],
      backgroundColor: AppColors.surface,
      elevation: 0,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
