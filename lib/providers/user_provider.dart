import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../models/group_model.dart';
import '../models/status_model.dart';

// ─── User State ───────────────────────────────────────────────────
class UserState {
  final List<UserModel> friends;
  final List<GroupModel> groups;
  final List<StatusModel> statuses;
  final Map<String, bool> selectedFriends; // friendId -> selected
  final Map<String, bool> selectedStatuses; // statusId -> selected
  final String? error;
  final bool isLoading;

  UserState({
    this.friends = const [],
    this.groups = const [],
    this.statuses = const [],
    this.selectedFriends = const {},
    this.selectedStatuses = const {},
    this.error,
    this.isLoading = false,
  });

  UserState copyWith({
    List<UserModel>? friends,
    List<GroupModel>? groups,
    List<StatusModel>? statuses,
    Map<String, bool>? selectedFriends,
    Map<String, bool>? selectedStatuses,
    String? error,
    bool? isLoading,
  }) {
    return UserState(
      friends: friends ?? this.friends,
      groups: groups ?? this.groups,
      statuses: statuses ?? this.statuses,
      selectedFriends: selectedFriends ?? this.selectedFriends,
      selectedStatuses: selectedStatuses ?? this.selectedStatuses,
      error: error,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// ─── User Notifier ────────────────────────────────────────────────
class UserNotifier extends StateNotifier<UserState> {
  UserNotifier() : super(UserState());

  // Initialize with demo data
  void initializeDemoUsers(
    List<UserModel> initialFriends,
    List<StatusModel> initialStatuses,
  ) {
    state = state.copyWith(
      friends: initialFriends,
      statuses: initialStatuses.where((s) => !s.isExpired).toList(),
    );
  }

  // Initialize demo groups with specific IDs
  void initializeDemoGroups(List<GroupModel> initialGroups) {
    state = state.copyWith(groups: initialGroups);
  }

  // Add friend
  void addFriend(String name) {
    if (name.trim().isEmpty) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final initials = name
          .split(' ')
          .map((w) => w[0].toUpperCase())
          .join()
          .substring(0, 2);

      final newFriend = UserModel(
        id: 'u${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        phone: '+237 6XX XXX XXX',
        avatar: initials,
        online: false,
      );

      state = state.copyWith(
        friends: [...state.friends, newFriend],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de l\'ajout de l\'ami',
      );
    }
  }

  // Remove friend
  void removeFriend(String friendId) {
    state = state.copyWith(
      friends: state.friends.where((f) => f.id != friendId).toList(),
    );
  }

  // Create group
  void createGroup(String name, List<String> memberIds) {
    if (name.trim().isEmpty || memberIds.isEmpty) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final newGroup = GroupModel(
        id: 'g${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        adminId: 'me',
        members: memberIds,
      );

      state = state.copyWith(
        groups: [...state.groups, newGroup],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de la création du groupe',
      );
    }
  }

  // Delete group
  void deleteGroup(String groupId) {
    state = state.copyWith(
      groups: state.groups.where((g) => g.id != groupId).toList(),
    );
  }

  // Update group
  void updateGroup(GroupModel updatedGroup) {
    state = state.copyWith(
      groups: state.groups
          .map((g) => g.id == updatedGroup.id ? updatedGroup : g)
          .toList(),
    );
  }

  // Add group members
  void addGroupMembers(String groupId, List<String> memberIds) {
    final group = state.groups.firstWhere(
      (g) => g.id == groupId,
      orElse: () => GroupModel(id: '', name: '', adminId: '', members: []),
    );

    if (group.id.isEmpty) return;

    // Add only new members
    final newMembers = {...group.members, ...memberIds}.toList();
    final updatedGroup = group.copyWith(members: newMembers);

    updateGroup(updatedGroup);
  }

  // Remove group member
  void removeGroupMember(String groupId, String memberId) {
    final group = state.groups.firstWhere(
      (g) => g.id == groupId,
      orElse: () => GroupModel(id: '', name: '', adminId: '', members: []),
    );

    if (group.id.isEmpty) return;

    final updatedMembers =
        group.members.where((m) => m != memberId).toList();
    final updatedGroup = group.copyWith(members: updatedMembers);

    updateGroup(updatedGroup);
  }

  // Leave group
  void leaveGroup(String groupId) {
    removeGroupMember(groupId, 'me');
  }

  // Add status
  void addStatus(String caption, {String? mediaUrl, String? mediaType}) {
    final newStatus = StatusModel(
      id: 's${DateTime.now().millisecondsSinceEpoch}',
      userId: 'me',
      caption: caption,
      media: mediaUrl != null
          ? StatusMedia(url: mediaUrl, type: mediaType ?? 'image')
          : null,
    );

    state = state.copyWith(statuses: [newStatus, ...state.statuses]);
  }

  // Delete status
  void deleteStatus(String statusId) {
    state = state.copyWith(
      statuses: state.statuses.where((s) => s.id != statusId).toList(),
    );
  }

  // Delete multiple statuses
  void deleteMultipleStatuses(List<String> statusIds) {
    state = state.copyWith(
      statuses: state.statuses.where((s) => !statusIds.contains(s.id)).toList(),
      selectedStatuses: {},
    );
  }

  // Delete multiple friends
  void deleteMultipleFriends(List<String> friendIds) {
    state = state.copyWith(
      friends: state.friends.where((f) => !friendIds.contains(f.id)).toList(),
      selectedFriends: {},
    );
  }

  // Toggle friend selection
  void toggleFriendSelection(String friendId) {
    final selected = {...state.selectedFriends};
    if (selected.containsKey(friendId)) {
      selected.remove(friendId);
    } else {
      selected[friendId] = true;
    }
    state = state.copyWith(selectedFriends: selected);
  }

  // Toggle status selection
  void toggleStatusSelection(String statusId) {
    final selected = {...state.selectedStatuses};
    if (selected.containsKey(statusId)) {
      selected.remove(statusId);
    } else {
      selected[statusId] = true;
    }
    state = state.copyWith(selectedStatuses: selected);
  }

  // Clear selections
  void clearSelections() {
    state = state.copyWith(selectedFriends: {}, selectedStatuses: {});
  }

  // Update friend online status
  void updateFriendOnlineStatus(String friendId, bool online) {
    state = state.copyWith(
      friends: state.friends
          .map((f) => f.id == friendId ? f.copyWith(online: online) : f)
          .toList(),
    );
  }

  // Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

// ─── Providers ────────────────────────────────────────────────────
final userProvider = StateNotifierProvider<UserNotifier, UserState>((ref) {
  return UserNotifier();
});

// Get all friends
final friendsProvider = Provider<List<UserModel>>((ref) {
  return ref.watch(userProvider).friends;
});

// Get friend by ID
final friendProvider = Provider.family<UserModel?, String>((ref, friendId) {
  return ref
      .watch(userProvider)
      .friends
      .cast<UserModel?>()
      .firstWhere((f) => f?.id == friendId, orElse: () => null);
});

// Get all groups
final groupsProvider = Provider<List<GroupModel>>((ref) {
  return ref.watch(userProvider).groups;
});

// Get group by ID
final groupProvider = Provider.family<GroupModel?, String>((ref, groupId) {
  return ref
      .watch(userProvider)
      .groups
      .cast<GroupModel?>()
      .firstWhere((g) => g?.id == groupId, orElse: () => null);
});

// Get all statuses (active only)
final activeStatusesProvider = Provider<List<StatusModel>>((ref) {
  return ref.watch(userProvider).statuses.where((s) => !s.isExpired).toList();
});

// Get all statuses
final allStatusesProvider = Provider<List<StatusModel>>((ref) {
  return ref.watch(userProvider).statuses;
});

// Get selected friend IDs
final selectedFriendsProvider = Provider<List<String>>((ref) {
  return ref.watch(userProvider).selectedFriends.keys.toList();
});

// Get selected status IDs
final selectedStatusesProvider = Provider<List<String>>((ref) {
  return ref.watch(userProvider).selectedStatuses.keys.toList();
});

// Get user error
final userErrorProvider = Provider<String?>((ref) {
  return ref.watch(userProvider).error;
});

// Get user loading state
final userLoadingProvider = Provider<bool>((ref) {
  return ref.watch(userProvider).isLoading;
});
