import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../providers/user_provider.dart';
import 'status_detail_screen.dart';

class StatusScreen extends ConsumerWidget {
  const StatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statuses = ref.watch(activeStatusesProvider);
    final friends = ref.watch(friendsProvider);

    if (statuses.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              AppStrings.statusesNoActive,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textTertiary,
                fontSize: 13,
                height: 1.8,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              width: 50,
              height: 50,
              child: const Center(
                child: Text(
                  '+',
                  style: TextStyle(
                    color: AppColors.background,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 20,
        mainAxisSpacing: 24,
        childAspectRatio: 0.85,
      ),
      itemCount: statuses.length,
      itemBuilder: (ctx, i) {
        final status = statuses[i];
        final userMatch = friends.where((friend) => friend.id == status.userId);
        final user = userMatch.isNotEmpty ? userMatch.first : (friends.isNotEmpty ? friends.first : null);

        if (user == null) return const SizedBox();

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => StatusDetailScreen(
                  statusText: status.caption,
                  userName: user.name,
                  userAvatar: user.avatar,
                  userAvatarColor: _getAvatarColor(user.id),
                ),
              ),
            );
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primary,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 45,
                  backgroundColor: _getAvatarColor(user.id),
                  child: Text(
                    user.avatar,
                    style: const TextStyle(
                      color: AppColors.background,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        );
      },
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
