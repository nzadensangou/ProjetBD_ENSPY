import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/call_model.dart';
import '../models/user_model.dart';
import '../constants/app_constants.dart';

// ─── Call State ───────────────────────────────────────────────────
class CallState {
  final List<CallModel> callHistory;
  final CallModel? activeCall;
  final int callElapsedSeconds; // seconds for active call
  final String? error;
  final bool isLoading;

  CallState({
    this.callHistory = const [],
    this.activeCall,
    this.callElapsedSeconds = 0,
    this.error,
    this.isLoading = false,
  });

  CallState copyWith({
    List<CallModel>? callHistory,
    CallModel? activeCall,
    int? callElapsedSeconds,
    String? error,
    bool? isLoading,
  }) {
    return CallState(
      callHistory: callHistory ?? this.callHistory,
      activeCall: activeCall,
      callElapsedSeconds: callElapsedSeconds ?? this.callElapsedSeconds,
      error: error,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// ─── Call Notifier ────────────────────────────────────────────────
class CallNotifier extends StateNotifier<CallState> {
  CallNotifier() : super(CallState());

  // Initialize with demo data
  void initializeDemoCallHistory(List<CallModel> initialCalls) {
    state = state.copyWith(callHistory: initialCalls);
  }

  // Start outgoing call
  void startOutgoingCall(UserModel friend, {String mediaType = 'audio'}) {
    state = state.copyWith(
      activeCall: CallModel(
        id: 'c${DateTime.now().millisecondsSinceEpoch}',
        friendId: friend.id,
        type: 'outgoing',
        mediaType: mediaType,
        duration: 0,
      ),
      callElapsedSeconds: 0,
    );
  }

  // Start incoming call
  void startIncomingCall(UserModel friend, {String mediaType = 'audio'}) {
    state = state.copyWith(
      activeCall: CallModel(
        id: 'c${DateTime.now().millisecondsSinceEpoch}',
        friendId: friend.id,
        type: 'incoming',
        mediaType: mediaType,
        duration: 0,
      ),
      callElapsedSeconds: 0,
    );
  }

  // Update call timer
  void updateCallTimer(int elapsedSeconds) {
    // Auto-hangup if max duration reached
    if (elapsedSeconds >= AppConstants.maxCallDuration) {
      endCall('outgoing');
      return;
    }

    state = state.copyWith(callElapsedSeconds: elapsedSeconds);
  }

  // End call (hangup)
  void endCall(String callType) {
    if (state.activeCall == null) return;

    try {
      // Create call record with media type
      final completedCall = CallModel(
        id: state.activeCall!.id,
        friendId: state.activeCall!.friendId,
        type: callType,
        mediaType: state.activeCall!.mediaType,
        duration: state.callElapsedSeconds,
        timestamp: DateTime.now(),
      );

      // Add to history
      final updatedHistory = [completedCall, ...state.callHistory];

      state = state.copyWith(
        activeCall: null,
        callElapsedSeconds: 0,
        callHistory: updatedHistory,
      );
    } catch (e) {
      state = state.copyWith(error: 'Erreur lors de la fin de l\'appel');
    }
  }

  // Reject incoming call
  void rejectIncomingCall() {
    if (state.activeCall == null || state.activeCall!.type != 'incoming') {
      return;
    }

    // Mark as missed
    final missedCall = CallModel(
      id: state.activeCall!.id,
      friendId: state.activeCall!.friendId,
      type: 'missed',
      mediaType: state.activeCall!.mediaType,
      duration: 0,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      activeCall: null,
      callElapsedSeconds: 0,
      callHistory: [missedCall, ...state.callHistory],
    );
  }

  // Accept incoming call
  void acceptIncomingCall() {
    if (state.activeCall == null) return;

    // Just continue the call (timer will start)
    state = state.copyWith(callElapsedSeconds: 0);
  }

  // Delete call from history
  void deleteCall(String callId) {
    state = state.copyWith(
      callHistory: state.callHistory.where((c) => c.id != callId).toList(),
    );
  }

  // Clear call history
  void clearCallHistory() {
    state = state.copyWith(callHistory: []);
  }

  // Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

// ─── Providers ────────────────────────────────────────────────────
final callProvider = StateNotifierProvider<CallNotifier, CallState>((ref) {
  return CallNotifier();
});

// Get active call
final activeCallProvider = Provider<CallModel?>((ref) {
  return ref.watch(callProvider).activeCall;
});

// Get call elapsed time
final callElapsedSecondsProvider = Provider<int>((ref) {
  return ref.watch(callProvider).callElapsedSeconds;
});

// Get call history
final callHistoryProvider = Provider<List<CallModel>>((ref) {
  return ref.watch(callProvider).callHistory;
});

// Get recent calls (last 10)
final recentCallsProvider = Provider<List<CallModel>>((ref) {
  final history = ref.watch(callProvider).callHistory;
  return history.take(10).toList();
});

// Get missed calls count
final missedCallsCountProvider = Provider<int>((ref) {
  return ref.watch(callProvider).callHistory.where((c) => c.isMissed).length;
});

// Format call elapsed time
final formattedCallTimeProvider = Provider<String>((ref) {
  final seconds = ref.watch(callProvider).callElapsedSeconds;
  final minutes = seconds ~/ 60;
  final secs = seconds % 60;
  final minStr = minutes.toString().padLeft(2, '0');
  final secStr = secs.toString().padLeft(2, '0');
  return '$minStr:$secStr';
});

// Get call error
final callErrorProvider = Provider<String?>((ref) {
  return ref.watch(callProvider).error;
});

// Get call loading state
final callLoadingProvider = Provider<bool>((ref) {
  return ref.watch(callProvider).isLoading;
});

// Check if there's an active call
final hasActiveCallProvider = Provider<bool>((ref) {
  return ref.watch(callProvider).activeCall != null;
});
