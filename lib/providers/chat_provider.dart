import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

// ─── Chat State ───────────────────────────────────────────────────
class ChatState {
  final Map<String, ConversationModel> conversations;
  final String? error;
  final bool isLoading;

  ChatState({
    this.conversations = const {},
    this.error,
    this.isLoading = false,
  });

  ChatState copyWith({
    Map<String, ConversationModel>? conversations,
    String? error,
    bool? isLoading,
  }) {
    return ChatState(
      conversations: conversations ?? this.conversations,
      error: error,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// ─── Chat Notifier ────────────────────────────────────────────────
class ChatNotifier extends StateNotifier<ChatState> {
  ChatNotifier() : super(ChatState());

  // Initialize with demo data
  void initializeDemoConversations(
    Map<String, List<MessageModel>> initialConversations,
  ) {
    final conversations = <String, ConversationModel>{};

    for (final entry in initialConversations.entries) {
      conversations[entry.key] = ConversationModel(
        conversationId: entry.key,
        type: "individual",
        messages: entry.value,
        lastMessageAt: entry.value.isNotEmpty
            ? entry.value.last.timestamp
            : DateTime.now(),
      );
    }

    state = state.copyWith(conversations: conversations);
  }

  // Get conversation by ID
  ConversationModel? getConversation(String conversationId) {
    return state.conversations[conversationId];
  }

  // Get all conversations sorted by last message
  List<ConversationModel> getAllConversations() {
    final convs = state.conversations.values.toList();
    convs.sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt));
    return convs;
  }

  // Get total unread count
  int getTotalUnreadCount() {
    return state.conversations.values.fold(
      0,
      (sum, conv) => sum + conv.unreadCount,
    );
  }

  // Send message
  void sendMessage(String conversationId, String text) {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final conv = state.conversations[conversationId];
      if (conv == null) {
        state = state.copyWith(
          isLoading: false,
          error: 'Conversation non trouvée',
        );
        return;
      }

      final newMessage = MessageModel(
        id: DateTime.now().millisecondsSinceEpoch,
        from: 'me',
        text: text,
        timestamp: DateTime.now(),
        read: true,
      );

      final updatedConv = conv.addMessage(newMessage);
      final updatedConversations = {...state.conversations};
      updatedConversations[conversationId] = updatedConv;

      state = state.copyWith(
        conversations: updatedConversations,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de l\'envoi du message',
      );
    }
  }

  // Mark conversation as read
  void markAsRead(String conversationId) {
    final conv = state.conversations[conversationId];
    if (conv == null) return;

    final updatedConv = conv.markAllAsRead();
    final updatedConversations = {...state.conversations};
    updatedConversations[conversationId] = updatedConv;

    state = state.copyWith(conversations: updatedConversations);
  }

  // Add or create conversation
  void createOrGetConversation(
    String conversationId,
    String type, {
    List<MessageModel>? initialMessages,
  }) {
    if (state.conversations.containsKey(conversationId)) {
      return;
    }

    final newConv = ConversationModel(
      conversationId: conversationId,
      type: type,
      messages: initialMessages ?? [],
    );

    final updatedConversations = {...state.conversations};
    updatedConversations[conversationId] = newConv;

    state = state.copyWith(conversations: updatedConversations);
  }

  // Delete conversation
  void deleteConversation(String conversationId) {
    final updatedConversations = {...state.conversations};
    updatedConversations.remove(conversationId);

    state = state.copyWith(conversations: updatedConversations);
  }

  // Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

// ─── Providers ────────────────────────────────────────────────────
final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier();
});

// Get all conversations
final allConversationsProvider = Provider<List<ConversationModel>>((ref) {
  final chat = ref.watch(chatProvider);
  return chat.conversations.values.toList()
    ..sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt));
});

// Get conversation by ID
final conversationProvider = Provider.family<ConversationModel?, String>((
  ref,
  conversationId,
) {
  return ref.watch(chatProvider).conversations[conversationId];
});

// Get total unread count
final totalUnreadProvider = Provider<int>((ref) {
  final chat = ref.watch(chatProvider);
  return chat.conversations.values.fold(
    0,
    (sum, conv) => sum + conv.unreadCount,
  );
});

// Get messages for conversation
final conversationMessagesProvider =
    Provider.family<List<MessageModel>, String>((ref, conversationId) {
      final conv = ref.watch(chatProvider).conversations[conversationId];
      return conv?.messages ?? [];
    });

// Get chat error
final chatErrorProvider = Provider<String?>((ref) {
  return ref.watch(chatProvider).error;
});

// Get chat loading state
final chatLoadingProvider = Provider<bool>((ref) {
  return ref.watch(chatProvider).isLoading;
});
