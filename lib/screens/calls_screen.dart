import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../models/user_model.dart';
import '../providers/call_provider.dart';
import '../providers/user_provider.dart';
import 'call_screen.dart';

class CallsScreen extends ConsumerWidget {
  const CallsScreen({Key? key}) : super(key: key);

  void _showRecallDialog(BuildContext context, WidgetRef ref, String friendId, String mediaType) {
    final friends = ref.read(friendsProvider);
    final friend = friends.firstWhere(
      (f) => f.id == friendId,
      orElse: () =>
          UserModel(id: friendId, name: 'Inconnu', phone: '', avatar: '?'),
    );

    final callTypeText = mediaType == "video" ? "appel vidéo" : "appel audio";

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Rappeler ?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          'Voulez-vous faire un $callTypeText à ${friend.name} ?',
          style: const TextStyle(color: AppColors.textTertiary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Non',
              style: TextStyle(color: AppColors.textTertiary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // Effectuer l'appel
              ref.read(callProvider.notifier).startOutgoingCall(friend);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CallScreen(friend: friend),
                ),
              );
            },
            child: const Text(
              'Oui',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calls = ref.watch(callHistoryProvider);

    if (calls.isEmpty) {
      return Center(
        child: Text(
          AppStrings.callsNoCalls,
          style: const TextStyle(color: AppColors.textTertiary, fontSize: 13),
        ),
      );
    }

    return ListView.builder(
      itemCount: calls.length,
      itemBuilder: (ctx, i) {
        final call = calls[i];
        // Icônes selon le type d'appel et le média
        final icon = call.isMissed
            ? (call.mediaType == "video" ? '📹❌' : '📵')
            : (call.isOutgoing
                ? (call.mediaType == "video" ? '📹➤' : '📞➤')
                : (call.mediaType == "video" ? '📹📥' : '📱'));
        final color = call.isMissed ? AppColors.error : AppColors.textPrimary;

        return GestureDetector(
          onTap: call.isMissed
              ? () => _showRecallDialog(context, ref, call.friendId, call.mediaType)
              : null,
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.surfaceSecondary),
              ),
            ),
            child: ListTile(
              leading: Container(
                decoration: BoxDecoration(
                  color: call.isMissed ? AppColors.surface : AppColors.surface,
                  shape: BoxShape.circle,
                ),
                width: 40,
                height: 40,
                child: Center(
                  child: Text(icon, style: const TextStyle(fontSize: 18)),
                ),
              ),
              title: Text(
                call.friendId,
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                call.typeDisplayName,
                style: const TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 12,
                ),
              ),
              trailing: Text(
                call.formattedDuration,
                style: const TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
