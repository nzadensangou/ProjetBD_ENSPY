import 'dart:convert';
import '../models/user_model.dart';
import '../models/conversation_model.dart';
import '../models/call_model.dart';

/// Service de stockage local pour l'app
/// Utilise SharedPreferences en mémoire (pour la démo)
/// À remplacer par une vraie DB (Hive, Sembast, etc.)
class StorageService {
  static final StorageService _instance = StorageService._internal();

  factory StorageService() {
    return _instance;
  }

  StorageService._internal();

  // Données stockées en mémoire (simulé)
  final Map<String, dynamic> _storage = {};

  // ─── User ─────────────────────────────────────────────────────────
  Future<void> saveUser(UserModel user) async {
    _storage['user'] = jsonEncode(user.toJson());
  }

  Future<UserModel?> getUser() async {
    final json = _storage['user'];
    if (json == null) return null;
    try {
      return UserModel.fromJson(jsonDecode(json));
    } catch (e) {
      return null;
    }
  }

  Future<void> clearUser() async {
    _storage.remove('user');
  }

  // ─── Auth Token ───────────────────────────────────────────────────
  Future<void> saveAuthToken(String token) async {
    _storage['authToken'] = token;
  }

  Future<String?> getAuthToken() async {
    return _storage['authToken'] as String?;
  }

  Future<void> clearAuthToken() async {
    _storage.remove('authToken');
  }

  // ─── Friends ──────────────────────────────────────────────────────
  Future<void> saveFriends(List<UserModel> friends) async {
    final json = friends.map((f) => f.toJson()).toList();
    _storage['friends'] = jsonEncode(json);
  }

  Future<List<UserModel>> getFriends() async {
    final json = _storage['friends'];
    if (json == null) return [];
    try {
      final list = jsonDecode(json) as List;
      return list
          .map((item) => UserModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // ─── Conversations ────────────────────────────────────────────────
  Future<void> saveConversations(
    Map<String, ConversationModel> conversations,
  ) async {
    final json = conversations.map((key, conv) => MapEntry(key, conv.toJson()));
    _storage['conversations'] = jsonEncode(json);
  }

  Future<Map<String, ConversationModel>> getConversations() async {
    final json = _storage['conversations'];
    if (json == null) return {};
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return map.map(
        (key, value) => MapEntry(
          key,
          ConversationModel.fromJson(value as Map<String, dynamic>),
        ),
      );
    } catch (e) {
      return {};
    }
  }

  // ─── Calls History ────────────────────────────────────────────────
  Future<void> saveCallHistory(List<CallModel> calls) async {
    final json = calls.map((c) => c.toJson()).toList();
    _storage['callHistory'] = jsonEncode(json);
  }

  Future<List<CallModel>> getCallHistory() async {
    final json = _storage['callHistory'];
    if (json == null) return [];
    try {
      final list = jsonDecode(json) as List;
      return list
          .map((item) => CallModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // ─── General ───────────────────────────────────────────────────────
  Future<void> saveData(String key, dynamic value) async {
    if (value == null) {
      _storage.remove(key);
    } else {
      _storage[key] = jsonEncode(value);
    }
  }

  Future<dynamic> getData(String key) async {
    final json = _storage[key];
    if (json == null) return null;
    try {
      return jsonDecode(json);
    } catch (e) {
      return null;
    }
  }

  Future<void> clearAll() async {
    _storage.clear();
  }

  // ─── Debug ────────────────────────────────────────────────────────
  void printStorage() {
    print('=== Storage Debug ===');
    _storage.forEach((key, value) {
      print('$key: ${value.toString().substring(0, 50)}...');
    });
  }
}
