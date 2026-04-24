import '../models/user_model.dart';
import '../models/group_model.dart';
import '../models/status_model.dart';
import 'storage_service.dart';

/// Service utilisateurs
/// Gère les amis, les groupes et les statuts
class UserService {
  static final UserService _instance = UserService._internal();
  final _storage = StorageService();

  factory UserService() {
    return _instance;
  }

  UserService._internal();

  // ─── Friends Management ───────────────────────────────────────────
  /// Ajoute un ami
  Future<bool> addFriend(String name) async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));

      // Validation
      if (name.trim().isEmpty) return false;

      // En production:
      // await http.post(
      //   Uri.parse('${API_URL}/friends'),
      //   body: jsonEncode({'name': name}),
      // );

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Récupère tous les amis
  Future<List<UserModel>> getFriends() async {
    try {
      return await _storage.getFriends();
    } catch (e) {
      return [];
    }
  }

  /// Cherche un ami par ID
  Future<UserModel?> getFriendById(String friendId) async {
    try {
      final friends = await getFriends();
      try {
        return friends.firstWhere((f) => f.id == friendId);
      } catch (e) {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  /// Supprime un ami
  Future<bool> removeFriend(String friendId) async {
    try {
      // En production:
      // await http.delete(
      //   Uri.parse('${API_URL}/friends/$friendId'),
      // );

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Met à jour le statut online d'un ami
  Future<bool> updateFriendStatus(String friendId, bool online) async {
    try {
      // En production: appelez via websocket ou polling

      return true;
    } catch (e) {
      return false;
    }
  }

  // ─── Group Management ──────────────────────────────────────────────
  /// Crée un groupe
  Future<GroupModel?> createGroup(String name, List<String> memberIds) async {
    try {
      await Future.delayed(const Duration(milliseconds: 400));

      // Validation
      if (name.trim().isEmpty || memberIds.isEmpty) return null;

      final group = GroupModel(
        id: 'g${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        adminId: 'me',
        members: memberIds,
      );

      // En production:
      // await http.post(
      //   Uri.parse('${API_URL}/groups'),
      //   body: jsonEncode(group.toJson()),
      // );

      return group;
    } catch (e) {
      return null;
    }
  }

  /// Ajoute des membres au groupe
  Future<bool> addGroupMembers(String groupId, List<String> memberIds) async {
    try {
      // En production:
      // await http.post(
      //   Uri.parse('${API_URL}/groups/$groupId/members'),
      //   body: jsonEncode({'memberIds': memberIds}),
      // );

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Retire un membre du groupe
  Future<bool> removeGroupMember(String groupId, String memberId) async {
    try {
      // En production:
      // await http.delete(
      //   Uri.parse('${API_URL}/groups/$groupId/members/$memberId'),
      // );

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Quitte un groupe
  Future<bool> leaveGroup(String groupId) async {
    try {
      return await removeGroupMember(groupId, 'me');
    } catch (e) {
      return false;
    }
  }

  /// Supprime un groupe
  Future<bool> deleteGroup(String groupId) async {
    try {
      // En production:
      // await http.delete(
      //   Uri.parse('${API_URL}/groups/$groupId'),
      // );

      return true;
    } catch (e) {
      return false;
    }
  }

  // ─── Status Management ────────────────────────────────────────────
  /// Publie un statut
  Future<StatusModel?> publishStatus(
    String caption, {
    String? mediaUrl,
    String? mediaType,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final status = StatusModel(
        id: 's${DateTime.now().millisecondsSinceEpoch}',
        userId: 'me',
        caption: caption,
        media: mediaUrl != null
            ? StatusMedia(url: mediaUrl, type: mediaType ?? 'image')
            : null,
      );

      // En production:
      // await http.post(
      //   Uri.parse('${API_URL}/statuses'),
      //   body: jsonEncode(status.toJson()),
      // );

      return status;
    } catch (e) {
      return null;
    }
  }

  /// Supprime un statut
  Future<bool> deleteStatus(String statusId) async {
    try {
      // En production:
      // await http.delete(
      //   Uri.parse('${API_URL}/statuses/$statusId'),
      // );

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Récupère les statuts actifs
  Future<List<StatusModel>> getActiveStatuses() async {
    try {
      // En production: appeler l'API pour les statuts récents

      return [];
    } catch (e) {
      return [];
    }
  }

  // ─── User Profile Search ──────────────────────────────────────────
  /// Cherche des utilisateurs par nom
  Future<List<UserModel>> searchUsers(String query) async {
    try {
      // En production:
      // await http.get(
      //   Uri.parse('${API_URL}/users/search?q=$query'),
      // );

      return [];
    } catch (e) {
      return [];
    }
  }

  /// Récupère le profil public d'un utilisateur
  Future<UserModel?> getUserProfile(String userId) async {
    try {
      // En production:
      // await http.get(
      //   Uri.parse('${API_URL}/users/$userId/profile'),
      // );

      return null;
    } catch (e) {
      return null;
    }
  }

  // ─── Blocking ──────────────────────────────────────────────────────
  /// Bloque un utilisateur
  Future<bool> blockUser(String userId) async {
    try {
      // En production:
      // await http.post(
      //   Uri.parse('${API_URL}/users/$userId/block'),
      // );

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Débloque un utilisateur
  Future<bool> unblockUser(String userId) async {
    try {
      // En production:
      // await http.post(
      //   Uri.parse('${API_URL}/users/$userId/unblock'),
      // );

      return true;
    } catch (e) {
      return false;
    }
  }
}
