import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

/// Widget réutilisable pour le champ d'entrée de message
class MessageInputField extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback? onAttach;
  final ValueChanged<String>? onChanged;
  final String? hint;
  final bool isLoading;

  const MessageInputField({
    Key? key,
    required this.controller,
    required this.onSend,
    this.onAttach,
    this.onChanged,
    this.hint,
    this.isLoading = false,
  }) : super(key: key);

  @override
  State<MessageInputField> createState() => _MessageInputFieldState();
}

class _MessageInputFieldState extends State<MessageInputField> {
  bool _isEmpty = true;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_updateEmptyState);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_updateEmptyState);
    super.dispose();
  }

  void _updateEmptyState() {
    setState(() {
      _isEmpty = widget.controller.text.isEmpty;
    });
  }

  void _send() {
    if (_isEmpty || widget.isLoading) return;
    widget.onSend();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.surfaceSecondary)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          // Attachment button (optional)
          if (widget.onAttach != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: widget.onAttach,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSecondary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.attach_file,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                ),
              ),
            ),

          // Text input
          Expanded(
            child: TextField(
              controller: widget.controller,
              onChanged: widget.onChanged,
              maxLines: 1,
              decoration: InputDecoration(
                hintText: widget.hint ?? AppStrings.chatMessage,
                hintStyle: const TextStyle(color: AppColors.textTertiary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: AppColors.surfaceSecondary,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
              ),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
              ),
              onSubmitted: (_) => _send(),
            ),
          ),

          const SizedBox(width: 8),

          // Send button
          GestureDetector(
            onTap: _send,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _isEmpty || widget.isLoading
                    ? AppColors.textTertiary
                    : AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: widget.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.background,
                          ),
                        ),
                      )
                    : const Text(
                        '➤',
                        style: TextStyle(
                          color: AppColors.background,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
