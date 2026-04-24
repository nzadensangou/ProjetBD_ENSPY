import '../models/message_model.dart';
import '../models/conversation_model.dart';
import 'storage_service.dart';

/// Service de chat
/// Gère les messages, les conversations et la synchronisation
class ChatService {
  static final ChatService _instance = ChatService._internal();
  final _storage = StorageService();

  factory ChatService() {
    return _instance;
  }

  ChatService._internal();

  // ─── Messages ──────────────────────────────────────────────────────
  /// Envoie un message à un ami
  /// En production, cela appellerait une API WebSocket ou REST
  Future<MessageModel?> sendMessage(String conversationId, String text) async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));

      // Créer le message
      final message = MessageModel(
        id: DateTime.now().millisecondsSinceEpoch,
        from: 'me',
        text: text,
        timestamp: DateTime.now(),
        read: true,
      );

      // En production:
      // final response = await http.post(
      //   Uri.parse('${API_URL}/messages'),
      //   headers: {'Authorization': 'Bearer $token'},
      //   body: jsonEncode({
      //     'conversationId': conversationId,
      //     'text': text,
      //   }),
      // );

      return message;
    } catch (e) {
      return null;
    }
  }

  /// Récupère les messages d'une conversation
  Future<List<MessageModel>> getMessages(String conversationId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 200));

      // En production:
      // final response = await http.get(
      //   Uri.parse('${API_URL}/conversations/$conversationId/messages'),
      //   headers: {'Authorization': 'Bearer $token'},
      // );

      final convs = await _storage.getConversations();
      final conv = convs[conversationId];
      return conv?.messages ?? [];
    } catch (e) {
      return [];
    }
  }

  /// Marque les messages comme lus
  Future<bool> markMessagesAsRead(String conversationId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 100));

      // En production:
      // await http.put(
      //   Uri.parse('${API_URL}/conversations/$conversationId/mark-read'),
      //   headers: {'Authorization': 'Bearer $token'},
      // );

      return true;
    } catch (e) {
      return false;
    }
  }

  // ─── Conversations ────────────────────────────────────────────────
  /// Récupère toutes les conversations
  Future<Map<String, ConversationModel>> getConversations() async {
    try {
      // En production: appeler une API
      return await _storage.getConversations();
    } catch (e) {
      return {};
    }
  }

  /// Crée une nouvelle conversation
  Future<ConversationModel?> createConversation(String friendId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));

      final conv = ConversationModel(
        conversationId: friendId,
        type: 'individual',
        messages: [],
      );

      // En production:
      // await http.post(
      //   Uri.parse('${API_URL}/conversations'),
      //   body: jsonEncode({'friendId': friendId}),
      // );

      return conv;
    } catch (e) {
      return null;
    }
  }

  /// Supprime une conversation
  Future<bool> deleteConversation(String conversationId) async {
    try {
      // En production:
      // await http.delete(
      //   Uri.parse('${API_URL}/conversations/$conversationId'),
      // );

      return true;
    } catch (e) {
      return false;
    }
  }

  // ─── Search ───────────────────────────────────────────────────────
  /// Cherche dans les messages
  Future<List<MessageModel>> searchMessages(
    String conversationId,
    String query,
  ) async {
    try {
      final messages = await getMessages(conversationId);
      return messages
          .where((m) => m.text.toLowerCase().contains(query.toLowerCase()))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // ─── Sync ────────────────────────────────────────────────────────
  /// Synchronise les messages avec le serveur
  /// À appeler périodiquement
  Future<void> syncMessages() async {
    try {
      // En production: chercher les nouveaux messages
      // et les fusionner localement
      await Future.delayed(const Duration(seconds: 2));
    } catch (e) {
      // Log error
    }
  }
}
