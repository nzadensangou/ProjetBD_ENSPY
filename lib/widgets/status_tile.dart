import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/status_model.dart';

/// Widget réutilisable pour une tuile de statut
class StatusTile extends StatelessWidget {
  final StatusModel status;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool isSelected;

  const StatusTile({
    super.key,
    required this.status,
    this.onTap,
    this.onLongPress,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: AppColors.surface,
          border: Border.all(
            color: isSelected ? AppColors.error : AppColors.surfaceSecondary,
            width: 2,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Media or placeholder
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: status.media != null
                  ? status.media!.type == 'video'
                        ? Container(
                            color: AppColors.surfaceSecondary,
                            child: const Center(
                              child: Icon(
                                Icons.play_circle,
                                color: AppColors.primary,
                                size: 48,
                              ),
                            ),
                          )
                        : Image.network(
                            status.media!.url,
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, err, stack) => Container(
                              color: _getPlaceholderBg(status.id),
                              child: Center(
                                child: Text(
                                  _getPlaceholderEmoji(status.id),
                                  style: const TextStyle(fontSize: 32),
                                ),
                              ),
                            ),
                          )
                  : Container(
                      color: _getPlaceholderBg(status.id),
                      child: Center(
                        child: Text(
                          _getPlaceholderEmoji(status.id),
                          style: const TextStyle(fontSize: 32),
                        ),
                      ),
                    ),
            ),

            // Gradient overlay
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.7)],
                ),
              ),
            ),

            // Caption and metadata
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (status.caption.isNotEmpty)
                    Text(
                      status.caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    '⏳ ${status.hoursRemaining.toStringAsFixed(1)}h',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Selection badge
            if (isSelected)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(4),
                  child: const Text(
                    '✓',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _getPlaceholderEmoji(String id) {
    const emojis = ['🌅', '🌆', '🎵', '🏞️', '🎨', '🌙'];
    return emojis[id.hashCode % emojis.length];
  }

  Color _getPlaceholderBg(String id) {
    const bgs = [
      Color(0xFF1a2a1a),
      Color(0xFF2a1a1a),
      Color(0xFF1a1a2a),
      Color(0xFF2a2a1a),
      Color(0xFF1a2a2a),
      Color(0xFF2a1a2a),
    ];
    return bgs[id.hashCode % bgs.length];
  }
}
