import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Widget réutilisable pour la barre de navigation inférieure
class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final int unreadCount;

  const BottomNavBar({
    Key? key,
    required this.currentIndex,
    required this.onTabSelected,
    this.unreadCount = 0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.surfaceSecondary),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTabSelected,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        elevation: 0,
        items: [
          // Messages tab
          BottomNavigationBarItem(
            icon: _buildIconWithBadge(
              icon: Icons.chat_bubble_outline,
              badge: unreadCount > 0 ? unreadCount : null,
              isSelected: currentIndex == 0,
            ),
            activeIcon: _buildIconWithBadge(
              icon: Icons.chat_bubble,
              badge: unreadCount > 0 ? unreadCount : null,
              isSelected: true,
            ),
            label: 'Messages',
          ),

          // Statuses tab
          BottomNavigationBarItem(
            icon: Icon(
              Icons.image_not_supported_outlined,
              color: currentIndex == 1 ? AppColors.primary : AppColors.textSecondary,
            ),
            activeIcon: const Icon(
              Icons.image_not_supported,
              color: AppColors.primary,
            ),
            label: 'Statuts',
          ),

          // Friends tab
          BottomNavigationBarItem(
            icon: Icon(
              Icons.people_outline,
              color: currentIndex == 2 ? AppColors.primary : AppColors.textSecondary,
            ),
            activeIcon: const Icon(
              Icons.people,
              color: AppColors.primary,
            ),
            label: 'Amis',
          ),

          // Calls tab
          BottomNavigationBarItem(
            icon: Icon(
              Icons.call_outlined,
              color: currentIndex == 3 ? AppColors.primary : AppColors.textSecondary,
            ),
            activeIcon: const Icon(
              Icons.call,
              color: AppColors.primary,
            ),
            label: 'Appels',
          ),
        ],
      ),
    );
  }

  Widget _buildIconWithBadge({
    required IconData icon,
    required int? badge,
    required bool isSelected,
  }) {
    return Stack(
      children: [
        Icon(
          icon,
          color: isSelected ? AppColors.primary : AppColors.textSecondary,
        ),
        if (badge != null && badge > 0)
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                badge > 99 ? '99+' : badge.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}
