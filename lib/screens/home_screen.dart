import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../models/user_model.dart';
import '../models/message_model.dart';
import '../models/status_model.dart';
import '../models/call_model.dart';
import '../models/group_model.dart';
import '../providers/chat_provider.dart';
import '../providers/user_provider.dart';
import '../providers/call_provider.dart';
import '../services/media_service.dart';
import '../widgets/bottom_nav_bar.dart';
import 'profile_screen.dart';
import 'chat_screen.dart';
import 'group_chat_screen.dart';
import 'incoming_call_screen.dart';
import 'select_friend_screen.dart';
import 'status_detail_screen.dart';
import 'call_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      setState(() => _currentTabIndex = _tabController.index);
    });

    // Initialize demo data on first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeDemoData();
    });
  }

  void _initializeDemoData() {
    final chatNotifier = ref.read(chatProvider.notifier);
    final userNotifier = ref.read(userProvider.notifier);
    final callNotifier = ref.read(callProvider.notifier);

    // Create initial conversations with demo messages
    final now = DateTime.now();
    final demoConversations = <String, List<MessageModel>>{
      'u1': [
        MessageModel(
          id: 1,
          from: 'u1',
          text: 'Salut ! Tu vas bien ?',
          timestamp: now.subtract(const Duration(hours: 1)),
          read: true,
        ),
        MessageModel(
          id: 2,
          from: 'me',
          text: 'Oui et toi ?',
          timestamp: now.subtract(const Duration(minutes: 58, seconds: 20)),
          read: true,
        ),
        MessageModel(
          id: 3,
          from: 'u1',
          text: 'Super merci 😄',
          timestamp: now.subtract(const Duration(minutes: 1)),
          read: false,
        ),
      ],
      'u2': [
        MessageModel(
          id: 4,
          from: 'u2',
          text: "T'as fini le TP ?",
          timestamp: now.subtract(const Duration(hours: 2)),
          read: true,
        ),
        MessageModel(
          id: 5,
          from: 'me',
          text: 'Presque…',
          timestamp: now.subtract(const Duration(hours: 1, minutes: 56, seconds: 40)),
          read: true,
        ),
      ],
      'u3': [
        MessageModel(
          id: 6,
          from: 'u3',
          text: 'On se retrouve à 14h ?',
          timestamp: now.subtract(const Duration(days: 1)),
          read: false,
        ),
      ],
      'u4': [],
      'g1': [
        MessageModel(
          id: 10,
          from: 'u1',
          text: 'Salut le groupe ! 👋',
          timestamp: now.subtract(const Duration(hours: 2)),
          read: true,
        ),
        MessageModel(
          id: 11,
          from: 'u3',
          text: 'Coucou ! Comment ça va ?',
          timestamp: now.subtract(const Duration(hours: 1, minutes: 50)),
          read: true,
        ),
        MessageModel(
          id: 12,
          from: 'me',
          text: 'Salut ! Tout va bien merci 😄',
          timestamp: now.subtract(const Duration(hours: 1, minutes: 45)),
          read: true,
        ),
      ],
      'g2': [
        MessageModel(
          id: 13,
          from: 'u1',
          text: 'Vous avez terminé le projet ?',
          timestamp: now.subtract(const Duration(hours: 5)),
          read: true,
        ),
        MessageModel(
          id: 14,
          from: 'u2',
          text: 'Presque, demain c\'est bon',
          timestamp: now.subtract(const Duration(hours: 4, minutes: 50)),
          read: true,
        ),
        MessageModel(
          id: 15,
          from: 'me',
          text: 'OK, on se le partage demain',
          timestamp: now.subtract(const Duration(hours: 4, minutes: 40)),
          read: true,
        ),
      ],
      'g3': [
        MessageModel(
          id: 16,
          from: 'u3',
          text: 'Réunion à 15h ?',
          timestamp: now.subtract(const Duration(minutes: 30)),
          read: false,
        ),
      ],
};

    // Create initial statuses with demo data
    final demoStatuses = [
      StatusModel(
        id: 's1',
        userId: 'u1',
        caption: 'En révision 📚',
        createdAt: now.subtract(const Duration(hours: 10)),
      ),
      StatusModel(
        id: 's2',
        userId: 'u3',
        caption: 'Nouveau projet 🚀',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      StatusModel(
        id: 's3',
        userId: 'u2',
        caption: 'Pause café ☕',
        createdAt: now.subtract(const Duration(hours: 40)),
      ),
    ];

    // Create initial call history with demo data
    final demoCalls = [
      CallModel(
        id: 'c1',
        friendId: 'u1',
        type: 'outgoing',
        duration: 42,
        timestamp: now.subtract(const Duration(hours: 3)),
      ),
      CallModel(
        id: 'c2',
        friendId: 'u3',
        type: 'missed',
        duration: 0,
        timestamp: now.subtract(const Duration(hours: 8)),
      ),
      CallModel(
        id: 'c3',
        friendId: 'u2',
        type: 'outgoing',
        duration: 60,
        timestamp: now.subtract(const Duration(days: 1)),
      ),
    ];

    // Initialize chats with demo data
    chatNotifier.initializeDemoConversations(demoConversations);

    // Demo friends
    final demoFriends = [
      UserModel(
        id: 'u1',
        name: 'Alice Martin',
        phone: '+237 6XX XXX XXX',
        avatar: 'A',
        online: true,
      ),
      UserModel(
        id: 'u2',
        name: 'Bob Dupont',
        phone: '+237 6XX XXX XXX',
        avatar: 'B',
        online: false,
      ),
      UserModel(
        id: 'u3',
        name: 'Clara Ngo',
        phone: '+237 6XX XXX XXX',
        avatar: 'C',
        online: true,
      ),
      UserModel(
        id: 'u4',
        name: 'David Koné',
        phone: '+237 6XX XXX XXX',
        avatar: 'D',
        online: false,
      ),
    ];

    userNotifier.initializeDemoUsers(demoFriends, demoStatuses);
    callNotifier.initializeDemoCallHistory(demoCalls);

    // Create demo groups with specific IDs matching conversations
    final demoGroups = [
      GroupModel(
        id: 'g1',
        name: 'Projet Dev',
        adminId: 'me',
        members: ['u1', 'u3'],
      ),
      GroupModel(
        id: 'g2',
        name: 'Travail',
        adminId: 'me',
        members: ['u1', 'u2'],
      ),
      GroupModel(
        id: 'g3',
        name: 'Meetup React',
        adminId: 'me',
        members: ['u3'],
      ),
    ];
    userNotifier.initializeDemoGroups(demoGroups);


  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalUnread = ref.watch(totalUnreadProvider);
    final activeCall = ref.watch(activeCallProvider);
    final friends = ref.watch(friendsProvider);

    // Show incoming call screen if there's an incoming call
    if (activeCall?.type == 'incoming' && activeCall?.id != null) {
      final friend = friends.firstWhere(
        (f) => f.id == activeCall!.friendId,
        orElse: () => UserModel(
          id: activeCall!.friendId,
          name: 'Unknown',
          phone: '',
          avatar: '?',
        ),
      );
      return IncomingCallScreen(friend: friend);
    }

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 0,
          title: const Text(
            '⚡ CHATENSPY',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSecondary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(6),
                  child: const Icon(
                    Icons.settings,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: TabBarView(
          controller: _tabController,
          children: const [
            _MessagesTab(),
            _StatusesTab(),
            _FriendsTab(),
            _CallsTab(),
          ],
        ),
        bottomNavigationBar: BottomNavBar(
          currentIndex: _currentTabIndex,
          onTabSelected: (index) {
            _tabController.animateTo(index);
          },
          unreadCount: totalUnread,
        ),
      ),
    );
  }
}

// ─── Messages Tab ─────────────────────────────────────────────────
class _MessagesTab extends ConsumerWidget {
  const _MessagesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversations = ref.watch(allConversationsProvider);
    final friends = ref.watch(friendsProvider);

    if (conversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              AppStrings.messagesNoConversations,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textTertiary,
                fontSize: 13,
                height: 1.8,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Show add friend modal
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: AppColors.surface,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  builder: (modalCtx) {
                    final friendController = TextEditingController();
                    var errors = <String, String>{};

                    return StatefulBuilder(
                      builder: (modalCtx, setModalState) => SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Ajouter un ami',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: friendController,
                                onChanged: (_) {
                                  if (errors.containsKey('name')) {
                                    setModalState(() => errors.remove('name'));
                                  }
                                },
                                decoration: InputDecoration(
                                  labelText: 'Nom *',
                                  hintText: 'Entrez le nom de l\'ami',
                                  labelStyle: const TextStyle(
                                    color: AppColors.textTertiary,
                                  ),
                                  errorText: errors['name'],
                                  errorStyle: const TextStyle(
                                    color: AppColors.error,
                                    fontSize: 12,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(
                                      color: errors.containsKey('name')
                                          ? AppColors.error
                                          : AppColors.surfaceSecondary,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                      color: AppColors.primary,
                                      width: 2,
                                    ),
                                  ),
                                  filled: true,
                                  fillColor: AppColors.surfaceSecondary,
                                ),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => Navigator.pop(modalCtx),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.surfaceSecondary,
                                      ),
                                      child: const Text(
                                        'Annuler',
                                        style: TextStyle(
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () {
                                        final name =
                                            friendController.text.trim();
                                        final addErrors =
                                            <String, String>{};

                                        if (name.isEmpty) {
                                          addErrors['name'] =
                                              'Le nom est requis';
                                        } else if (name.length < 2) {
                                          addErrors['name'] =
                                              'Min 2 caractères';
                                        } else if (name.length > 50) {
                                          addErrors['name'] =
                                              'Max 50 caractères';
                                        } else if (!RegExp(
                                                r"^[a-zA-Z\s\-']+$")
                                            .hasMatch(name)) {
                                          addErrors['name'] =
                                              'Lettres seulement';
                                        }

                                        if (addErrors.isNotEmpty) {
                                          setModalState(() => errors =
                                              addErrors);
                                        } else {
                                          ref
                                              .read(userProvider.notifier)
                                              .addFriend(name);
                                          Navigator.pop(modalCtx);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Ami ajouté avec succès',
                                              ),
                                              backgroundColor:
                                                  AppColors.success,
                                              duration:
                                                  Duration(seconds: 2),
                                            ),
                                          );
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                      ),
                                      child: const Text(
                                        'Ajouter',
                                        style: TextStyle(
                                          color: AppColors.background,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: const Text('Ajouter un ami'),
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        ListView.builder(
          itemCount: conversations.length,
          itemBuilder: (ctx, i) {
            final conv = conversations[i];
            final friend = friends.firstWhere(
              (f) => f.id == conv.conversationId,
              orElse: () => UserModel(
                id: conv.conversationId,
                name: 'Inconnu',
                phone: '',
                avatar: '?',
              ),
            );

        return ListTile(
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
            style: const TextStyle(color: AppColors.textPrimary),
          ),
          subtitle: Text(
            conv.preview,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textTertiary, fontSize: 12),
          ),
          trailing: conv.unreadCount > 0
              ? Container(
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(6),
                  child: Text(
                    conv.unreadCount.toString(),
                    style: const TextStyle(
                      color: AppColors.background,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : null,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ChatScreen(friend: friend)),
            );
          },
          onLongPress: () {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: AppColors.surface,
                title: const Text(
                  'Supprimer cette discussion ?',
                  style: TextStyle(color: AppColors.textPrimary),
                ),
                content: Text(
                  'La discussion avec ${friend.name} sera supprimée.',
                  style: const TextStyle(color: AppColors.textTertiary),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text(
                      'Annuler',
                      style: TextStyle(color: AppColors.textTertiary),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      ref.read(chatProvider.notifier).deleteConversation(conv.conversationId);
                      Navigator.pop(ctx);
                    },
                    child: const Text(
                      'Supprimer',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ),

        // FAB "+ pour ajouter un ami
        Positioned(
          bottom: 20,
          right: 20,
          child: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SelectFriendScreen(),
                ),
              );
            },
            backgroundColor: AppColors.primary,
            child: const Icon(
              Icons.add,
              color: AppColors.background,
              size: 28,
            ),
          ),
        ),
      ],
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

// ─── Statuses Tab ─────────────────────────────────────────────────
class _StatusesTab extends ConsumerStatefulWidget {
  const _StatusesTab();

  @override
  ConsumerState<_StatusesTab> createState() => _StatusesTabState();
}

class _StatusesTabState extends ConsumerState<_StatusesTab> {
  late TextEditingController _captionController;
  bool _showModal = false;
  Set<String> _selectedStatuses = {};
  File? _selectedStatusImage;
  bool _isUploadingStatus = false;

  @override
  void initState() {
    super.initState();
    _captionController = TextEditingController();
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  void _addStatus() async {
    final caption = _captionController.text.trim();
    if (caption.isEmpty) return;

    setState(() => _isUploadingStatus = true);

    try {
      String? mediaUrl;
      if (_selectedStatusImage != null) {
        final mediaService = MediaService();
        mediaUrl = await mediaService.uploadImage(_selectedStatusImage!);
      }

      if (mounted) {
        ref.read(userProvider.notifier).addStatus(
          caption,
          mediaUrl: mediaUrl,
          mediaType: mediaUrl != null ? 'image' : null,
        );

        _captionController.clear();
        setState(() {
          _showModal = false;
          _selectedStatusImage = null;
          _isUploadingStatus = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Statut publié'),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUploadingStatus = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _selectStatusImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null && mounted) {
      setState(() => _selectedStatusImage = File(file.path));
    }
  }

  void _toggleStatusSelection(String statusId) {
    setState(() {
      if (_selectedStatuses.contains(statusId)) {
        _selectedStatuses.remove(statusId);
      } else {
        _selectedStatuses.add(statusId);
      }
    });
  }

  void _deleteSelectedStatuses() {
    if (_selectedStatuses.isEmpty) return;
    ref.read(userProvider.notifier).deleteMultipleStatuses(_selectedStatuses.toList());
    setState(() => _selectedStatuses.clear());
  }

  @override
  Widget build(BuildContext context) {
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
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Appuyez sur',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textTertiary,
                fontSize: 12,
              ),
            ),
            Text(
              '+',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'pour publier',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textTertiary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: statuses.length,
          itemBuilder: (ctx, i) {
            final status = statuses[i];
            final friend = friends.firstWhere(
              (f) => f.id == status.userId,
              orElse: () => UserModel(
                id: status.userId,
                name: 'Inconnu',
                phone: '',
                avatar: '?',
              ),
            );
            final isSelected = _selectedStatuses.contains(status.id);

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => StatusDetailScreen(
                      statusText: status.caption,
                      userName: friend.name,
                      userAvatar: friend.avatar,
                      userAvatarColor: _getAvatarColor(friend.id),
                    ),
                  ),
                );
              },
              onLongPress: () => _toggleStatusSelection(status.id),
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: AppColors.surface,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.error.withValues(alpha: 0.5)
                        : AppColors.surfaceSecondary,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  leading: Stack(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: _getAvatarColor(friend.id),
                        child: Text(
                          friend.avatar,
                          style: const TextStyle(
                            color: AppColors.background,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      if (friend.online)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.surface,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  title: Text(
                    friend.name,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(
                    status.caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 12,
                    ),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '⏳ ${status.hoursRemaining.toStringAsFixed(1)}h',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (isSelected)
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text(
                              '✓',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),

        // Delete button (when items selected)
        if (_selectedStatuses.isNotEmpty)
          Positioned(
            bottom: 80,
            left: 16,
            right: 16,
            child: GestureDetector(
              onTap: _deleteSelectedStatuses,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.error.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: Text(
                    '🗑️ Supprimer (${_selectedStatuses.length})',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          bottom: 16,
          right: 16,
          child: GestureDetector(
            onTap: () => setState(() => _showModal = true),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              width: 56,
              height: 56,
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
          ),
        ),

        // Modal overlay
        if (_showModal)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            top: 0,
            child: GestureDetector(
              onTap: () => setState(() => _showModal = false),
              child: Container(
                color: Colors.black54,
                child: GestureDetector(
                  onTap: () {},
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Nouveau statut',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _captionController,
                            decoration: InputDecoration(
                              hintText: 'Votre statut...',
                              hintStyle: const TextStyle(
                                color: AppColors.textTertiary,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: AppColors.surfaceSecondary,
                                ),
                              ),
                              filled: true,
                              fillColor: AppColors.surfaceSecondary,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                            ),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                            ),
                            maxLines: 3,
                            maxLength: 150,
                          ),
                          const SizedBox(height: 16),
                          // Image preview or button
                          if (_selectedStatusImage != null)
                            Column(
                              children: [
                                Container(
                                  width: double.infinity,
                                  height: 150,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: AppColors.surfaceSecondary,
                                  ),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.file(
                                        _selectedStatusImage!,
                                        fit: BoxFit.cover,
                                      ),
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: GestureDetector(
                                          onTap: () => setState(
                                              () => _selectedStatusImage = null),
                                          child: Container(
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: AppColors.error,
                                            ),
                                            padding: const EdgeInsets.all(4),
                                            child: const Icon(
                                              Icons.close,
                                              size: 16,
                                              color: AppColors.background,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                            )
                          else
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: ElevatedButton.icon(
                                onPressed: _selectStatusImage,
                                icon: const Icon(Icons.image),
                                label: const Text('Ajouter une image'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.surfaceSecondary,
                                  foregroundColor: AppColors.primary,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 16,
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: _isUploadingStatus
                                      ? null
                                      : () {
                                          setState(() {
                                            _showModal = false;
                                            _selectedStatusImage = null;
                                          });
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.surfaceSecondary,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                  ),
                                  child: const Text(
                                    'Annuler',
                                    style: TextStyle(
                                      color: AppColors.textTertiary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed:
                                      _isUploadingStatus ? null : _addStatus,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                  ),
                                  child: _isUploadingStatus
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              AppColors.background,
                                            ),
                                          ),
                                        )
                                      : const Text(
                                          'Publier',
                                          style: TextStyle(
                                            color: AppColors.background,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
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

// ─── Friends Tab ─────────────────────────────────────────────────
class _FriendsTab extends ConsumerStatefulWidget {
  const _FriendsTab();

  @override
  ConsumerState<_FriendsTab> createState() => _FriendsTabState();
}

class _FriendsTabState extends ConsumerState<_FriendsTab> {
  late TextEditingController _groupNameController;
  Set<String> _selectedMembers = {};
  bool _showGroupModal = false;

  @override
  void initState() {
    super.initState();
    _groupNameController = TextEditingController();
  }

  @override
  void dispose() {
    _groupNameController.dispose();
    super.dispose();
  }

  void _createGroup() {
    final name = _groupNameController.text.trim();
    if (name.isEmpty || _selectedMembers.isEmpty) return;

    ref.read(userProvider.notifier).createGroup(name, _selectedMembers.toList());
    _groupNameController.clear();
    _selectedMembers.clear();
    setState(() => _showGroupModal = false);
  }

  void _toggleMember(String memberId) {
    setState(() {
      if (_selectedMembers.contains(memberId)) {
        _selectedMembers.remove(memberId);
      } else {
        _selectedMembers.add(memberId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final groups = ref.watch(groupsProvider);
    final friends = ref.watch(friendsProvider); // For group creation modal

    return Stack(
      children: [
        ListView(
          children: [
            // Groups section
            if (groups.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'Aucun groupe\nCliquez sur le bouton pour créer un groupe',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Text(
                  'MES GROUPES',
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
              ...groups.map((group) {
                return ListTile(
                  onTap: () {
                    final friends = ref.watch(friendsProvider);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => GroupChatScreen(
                          group: group,
                          friends: friends,
                        ),
                      ),
                    );
                  },
                  onLongPress: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: AppColors.surface,
                        title: const Text(
                          'Supprimer ce groupe ?',
                          style: TextStyle(color: AppColors.textPrimary),
                        ),
                        content: Text(
                          'Le groupe ${group.name} sera supprimé.',
                          style: const TextStyle(color: AppColors.textTertiary),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text(
                              'Annuler',
                              style: TextStyle(color: AppColors.textTertiary),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              ref.read(userProvider.notifier).deleteGroup(group.id);
                              Navigator.pop(ctx);
                            },
                            child: const Text(
                              'Supprimer',
                              style: TextStyle(color: AppColors.error),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  leading: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: _getAvatarColor(group.id),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        group.name.substring(0, 1).toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.background,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    group.name,
                    style: const TextStyle(color: AppColors.textPrimary),
                  ),
                  subtitle: Text(
                    '👥 ${group.memberCount} membres',
                    style: const TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 12,
                    ),
                  ),
                );
              }),
            ],

            const SizedBox(height: 80), // Space for FAB
          ],
        ),

        // FAB for group creation
        Positioned(
          bottom: 16,
          left: 18,
          child: GestureDetector(
            onTap: () => setState(() => _showGroupModal = true),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C63FF).withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              width: 50,
              height: 50,
              child: const Center(
                child: Text(
                  'G',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),

        // Group creation modal
        if (_showGroupModal)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            top: 0,
            child: GestureDetector(
              onTap: () => setState(() => _showGroupModal = false),
              child: Container(
                color: Colors.black54,
                child: GestureDetector(
                  onTap: () {},
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                      ),
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.8,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Créer un groupe',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _groupNameController,
                                  decoration: InputDecoration(
                                    hintText: 'Nom du groupe...',
                                    hintStyle: const TextStyle(
                                      color: AppColors.textTertiary,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(
                                        color: AppColors.surfaceSecondary,
                                      ),
                                    ),
                                    filled: true,
                                    fillColor: AppColors.surfaceSecondary,
                                    contentPadding:
                                        const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                  ),
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Members selection
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              'Sélectionner des membres (${_selectedMembers.length} choisi${_selectedMembers.length > 1 ? 's' : ''})',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ),

                          // Members list
                          Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              itemCount: friends.length,
                              itemBuilder: (ctx, i) {
                                final friend = friends[i];
                                final isSelected =
                                    _selectedMembers.contains(friend.id);

                                return GestureDetector(
                                  onTap: () => _toggleMember(friend.id),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                      horizontal: 12,
                                    ),
                                    margin: const EdgeInsets.only(bottom: 8),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.primary.withValues(alpha: 0.1)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.primary.withValues(alpha: 0.3)
                                            : Colors.transparent,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 20,
                                          height: 20,
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: isSelected
                                                  ? AppColors.primary
                                                  : AppColors.textTertiary,
                                              width: 2,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(4),
                                            color: isSelected
                                                ? AppColors.primary
                                                : Colors.transparent,
                                          ),
                                          child: isSelected
                                              ? const Center(
                                                  child: Text(
                                                    '✓',
                                                    style: TextStyle(
                                                      color: AppColors
                                                          .background,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                )
                                              : null,
                                        ),
                                        const SizedBox(width: 12),
                                        CircleAvatar(
                                          radius: 16,
                                          backgroundColor:
                                              _getAvatarColor(friend.id),
                                          child: Text(
                                            friend.avatar,
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.background,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            friend.name,
                                            style: const TextStyle(
                                              color: AppColors.textPrimary,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                          // Action buttons
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () =>
                                        setState(() => _showGroupModal = false),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          AppColors.surfaceSecondary,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                    ),
                                    child: const Text(
                                      'Annuler',
                                      style: TextStyle(
                                        color: AppColors.textTertiary,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: _selectedMembers.isEmpty ||
                                            _groupNameController.text.isEmpty
                                        ? null
                                        : _createGroup,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      disabledBackgroundColor:
                                          AppColors.textTertiary,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                    ),
                                    child: const Text(
                                      'Créer',
                                      style: TextStyle(
                                        color: AppColors.background,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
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

// ─── Calls Tab ────────────────────────────────────────────────────
// ─── Calls Tab ────────────────────────────────────────────────────
class _CallsTab extends ConsumerWidget {
  const _CallsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calls = ref.watch(callHistoryProvider);
    final friends = ref.watch(friendsProvider);

    if (calls.isEmpty) {
      return Center(
        child: Text(
          AppStrings.callsNoCalls,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textTertiary, fontSize: 13),
        ),
      );
    }

    return ListView.builder(
      itemCount: calls.length,
      itemBuilder: (ctx, i) {
        final call = calls[i];
        final friend = friends.firstWhere(
          (f) => f.id == call.friendId,
          orElse: () => UserModel(
            id: call.friendId,
            name: 'Inconnu',
            phone: '',
            avatar: '?',
          ),
        );

        final isMissed = call.isMissed;
        final icon = isMissed ? '📵' : (call.isOutgoing ? '📞' : '📱');

        return Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.surfaceSecondary),
            ),
          ),
          child: ListTile(
            leading: Container(
              decoration: BoxDecoration(
                color: isMissed ? AppColors.surface : AppColors.surface,
                shape: BoxShape.circle,
              ),
              width: 40,
              height: 40,
              child: Center(
                child: Text(icon, style: const TextStyle(fontSize: 18)),
              ),
            ),
            title: Text(
              friend.name,
              style: TextStyle(
                color: isMissed ? AppColors.error : AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            subtitle: Row(
              children: [
                Text(
                  call.typeDisplayName,
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '·',
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatCallDate(call.timestamp),
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            trailing: Text(
              call.formattedDuration,
              style: const TextStyle(
                color: AppColors.textTertiary,
                fontSize: 12,
              ),
            ),
            onTap: isMissed
                ? () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: AppColors.surface,
                        title: const Text(
                          'Rappeler ?',
                          style: TextStyle(color: AppColors.textPrimary),
                        ),
                        content: Text(
                          'Voulez-vous rappeler ${friend.name} ?',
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
                : null,
            onLongPress: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: AppColors.surface,
                  title: const Text(
                    'Supprimer cet appel ?',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                  content: Text(
                    'L\'appel avec ${friend.name} sera supprimé.',
                    style: const TextStyle(color: AppColors.textTertiary),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text(
                        'Annuler',
                        style: TextStyle(color: AppColors.textTertiary),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        ref.read(callProvider.notifier).deleteCall(call.id);
                        Navigator.pop(ctx);
                      },
                      child: const Text(
                        'Supprimer',
                        style: TextStyle(color: AppColors.error),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  String _formatCallDate(DateTime timestamp) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final callDate = DateTime(timestamp.year, timestamp.month, timestamp.day);

    if (callDate == today) {
      return 'Aujourd\'hui';
    } else if (callDate == yesterday) {
      return 'Hier';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }
}
