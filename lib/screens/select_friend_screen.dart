import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_colors.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';
import 'chat_screen.dart';

class SelectFriendScreen extends ConsumerStatefulWidget {
  const SelectFriendScreen({super.key});

  @override
  ConsumerState<SelectFriendScreen> createState() => _SelectFriendScreenState();
}

class _SelectFriendScreenState extends ConsumerState<SelectFriendScreen> {
  late TextEditingController _searchController;
  List<UserModel> _filteredFriends = [];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _filterFriends('');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterFriends(String query) {
    final friends = ref.read(friendsProvider);
    if (query.isEmpty) {
      setState(() => _filteredFriends = friends);
    } else {
      setState(() {
        _filteredFriends = friends
            .where(
              (friend) =>
                  friend.name.toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
      });
    }
  }

  void _openChat(UserModel friend) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ChatScreen(friend: friend)),
    ).then((_) {
      // Automatiquement redirigé vers la page Messages au retour du ChatScreen
      if (mounted) {
        Navigator.pop(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Sélectionner un ami',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _filterFriends,
              decoration: InputDecoration(
                hintText: 'Rechercher un ami...',
                hintStyle: const TextStyle(color: AppColors.textTertiary),
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.textTertiary,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.close,
                          color: AppColors.textTertiary,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          _filterFriends('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: AppColors.surfaceSecondary,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: AppColors.surfaceSecondary,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 2,
                  ),
                ),
                filled: true,
                fillColor: AppColors.surfaceSecondary,
              ),
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          ),

          // Friends list
          Expanded(
            child: _filteredFriends.isEmpty
                ? Center(
                    child: Text(
                      _searchController.text.isEmpty
                          ? 'Aucun ami disponible'
                          : 'Aucun résultat trouvé',
                      style: const TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 14,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredFriends.length,
                    itemBuilder: (context, index) {
                      final friend = _filteredFriends[index];
                      return ListTile(
                        onTap: () => _openChat(friend),
                        leading: CircleAvatar(
                          backgroundColor: _getAvatarColor(friend.id),
                          child: Text(
                            friend.avatar,
                            style: const TextStyle(
                              color: AppColors.background,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          friend.name,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          friend.online ? 'En ligne' : 'Hors ligne',
                          style: TextStyle(
                            color: friend.online
                                ? AppColors.success
                                : AppColors.textTertiary,
                            fontSize: 12,
                          ),
                        ),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: AppColors.textTertiary,
                        ),
                      );
                    },
                  ),
          ),
        ],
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
