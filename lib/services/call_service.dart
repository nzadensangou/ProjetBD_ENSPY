import '../models/call_model.dart';
import '../models/user_model.dart';
import 'storage_service.dart';

/// Service d'appels
/// Gère les appels, la durée et l'historique
class CallService {
  static final CallService _instance = CallService._internal();
  final _storage = StorageService();

  factory CallService() {
    return _instance;
  }

  CallService._internal();

  // ─── Call Initiation ──────────────────────────────────────────────
  /// Démarre un appel sortant
  Future<CallModel?> initiateOutgoingCall(UserModel friend) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));

      // En production: configurer la connexion VoIP
      // via Twilio, Agora, ou similaire

      final call = CallModel(
        id: 'c${DateTime.now().millisecondsSinceEpoch}',
        friendId: friend.id,
        type: 'outgoing',
        duration: 0,
      );

      return call;
    } catch (e) {
      return null;
    }
  }

  /// Démarre un appel entrant
  Future<CallModel?> initiateIncomingCall(UserModel friend) async {
    try {
      final call = CallModel(
        id: 'c${DateTime.now().millisecondsSinceEpoch}',
        friendId: friend.id,
        type: 'incoming',
        duration: 0,
      );

      // En production: déclencher une notification
      // et la sonnerie

      return call;
    } catch (e) {
      return null;
    }
  }

  // ─── Call Control ─────────────────────────────────────────────────
  /// Répond à un appel entrant
  Future<bool> acceptCall(CallModel call) async {
    try {
      // En production: établir la connexion audio

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Refuse un appel entrant
  Future<bool> rejectCall(CallModel call) async {
    try {
      // En production: terminer la connexion
      // Enregistrer comme appel manqué

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Termine un appel
  Future<bool> endCall(CallModel call) async {
    try {
      // En production: fermer la connexion audio

      // Enregistrer dans l'historique
      await saveCallToHistory(call);

      return true;
    } catch (e) {
      return false;
    }
  }

  // ─── Call History ────────────────────────────────────────────────
  /// Enregistre un appel dans l'historique
  Future<void> saveCallToHistory(CallModel call) async {
    try {
      // En production: envoyer à l'API
      // await http.post(
      //   Uri.parse('${API_URL}/calls/history'),
      //   body: jsonEncode(call.toJson()),
      // );

      final history = await getCallHistory();
      history.insert(0, call);
      await _storage.saveCallHistory(history);
    } catch (e) {
      // Log error
    }
  }

  /// Récupère l'historique des appels
  Future<List<CallModel>> getCallHistory() async {
    try {
      return await _storage.getCallHistory();
    } catch (e) {
      return [];
    }
  }

  /// Récupère les appels manqués
  Future<List<CallModel>> getMissedCalls() async {
    try {
      final history = await getCallHistory();
      return history.where((c) => c.isMissed).toList();
    } catch (e) {
      return [];
    }
  }

  /// Récupère le nombre d'appels manqués
  Future<int> getMissedCallCount() async {
    try {
      final missed = await getMissedCalls();
      return missed.length;
    } catch (e) {
      return 0;
    }
  }

  /// Supprime un appel de l'historique
  Future<bool> deleteCallFromHistory(String callId) async {
    try {
      final history = await getCallHistory();
      history.removeWhere((c) => c.id == callId);
      await _storage.saveCallHistory(history);

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Vide l'historique des appels
  Future<bool> clearCallHistory() async {
    try {
      await _storage.saveCallHistory([]);
      return true;
    } catch (e) {
      return false;
    }
  }

  // ─── Call Quality ────────────────────────────────────────────────
  /// Obtient les statistiques de qualité d'appel
  /// À implémenter avec une vraie librairie VoIP
  Future<Map<String, dynamic>> getCallQuality() async {
    try {
      // En production: obtenir les métriques de
      // signal, latence, jitter, etc.

      return {
        'signal': 'strong',
        'latency': 45,
        'jitter': 5,
        'packetLoss': 0.2,
      };
    } catch (e) {
      return {};
    }
  }

  // ─── Permissions ──────────────────────────────────────────────────
  /// Vérifie et demande les permissions microphone/caméra
  /// À implémenter avec permission_handler
  Future<bool> requestCallPermissions() async {
    try {
      // TODO: Implémenter avec permission_handler
      // final status = await Permission.microphone.request();
      // return status.isGranted;

      return true;
    } catch (e) {
      return false;
    }
  }
}
