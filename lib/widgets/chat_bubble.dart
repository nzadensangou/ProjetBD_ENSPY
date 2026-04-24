import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/message_model.dart';
import '../utils/formatters.dart';

/// Widget réutilisable pour une bulle de chat
class ChatBubble extends StatelessWidget {
  final MessageModel message;
  final bool isFromMe;
  final bool showTime;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isFromMe,
    this.showTime = true,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isFromMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isFromMe ? AppColors.primary : AppColors.surfaceSecondary,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(isFromMe ? 14 : 4),
            bottomRight: Radius.circular(isFromMe ? 4 : 14),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: isFromMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            // Message text
            Text(
              message.text,
              style: TextStyle(
                fontSize: 13,
                color: isFromMe ? AppColors.background : AppColors.textPrimary,
              ),
            ),

            // Time and read status
            if (showTime) ...[
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    Formatters.formatTime(message.timestamp),
                    style: TextStyle(
                      fontSize: 10,
                      color: isFromMe
                          ? AppColors.background.withValues(alpha: 0.7)
                          : AppColors.textTertiary,
                    ),
                  ),
                  if (isFromMe) ...[
                    const SizedBox(width: 4),
                    Text(
                      message.read ? '✓✓' : '✓',
                      style: TextStyle(
                        fontSize: 9,
                        color: isFromMe
                            ? AppColors.background.withValues(alpha: 0.7)
                            : AppColors.textTertiary,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
