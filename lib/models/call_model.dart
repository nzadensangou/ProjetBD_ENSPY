class CallModel {
  final String id;
  final String friendId; // userId of the other person
  final String type; // "outgoing", "incoming", "missed"
  final String mediaType; // "audio" or "video"
  final int duration; // in seconds
  final DateTime timestamp;

  CallModel({
    required this.id,
    required this.friendId,
    required this.type,
    this.mediaType = "audio",
    required this.duration,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  // Format duration for display (e.g., "42s", "1m 30s")
  String get formattedDuration {
    if (duration < 60) {
      return "${duration}s";
    }
    final minutes = duration ~/ 60;
    final seconds = duration % 60;
    return "${minutes}m ${seconds}s";
  }

  // Check if call is missed
  bool get isMissed => type == "missed";

  // Check if call is outgoing
  bool get isOutgoing => type == "outgoing";

  // Check if call is incoming
  bool get isIncoming => type == "incoming";

  // Get call type display name
  String get typeDisplayName {
    final callType = switch (type) {
      "outgoing" => "Appel sortant",
      "incoming" => "Appel entrant",
      "missed" => "Appel manqué",
      _ => "Appel",
    };

    final mediaTypeText = mediaType == "video" ? "vidéo" : "audio";
    return "$callType ($mediaTypeText)";
  }

  // Get media type display name
  String get mediaTypeDisplayName => mediaType == "video" ? "Vidéo" : "Audio";

  // Copy With
  CallModel copyWith({
    String? id,
    String? friendId,
    String? type,
    String? mediaType,
    int? duration,
    DateTime? timestamp,
  }) {
    return CallModel(
      id: id ?? this.id,
      friendId: friendId ?? this.friendId,
      type: type ?? this.type,
      mediaType: mediaType ?? this.mediaType,
      duration: duration ?? this.duration,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'friendId': friendId,
      'type': type,
      'mediaType': mediaType,
      'duration': duration,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  // Create from JSON
  factory CallModel.fromJson(Map<String, dynamic> json) {
    return CallModel(
      id: json['id'] as String,
      friendId: json['friendId'] as String,
      type: json['type'] as String,
      mediaType: json['mediaType'] as String? ?? 'audio',
      duration: json['duration'] as int,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CallModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'CallModel(id: $id, friendId: $friendId, type: $type, mediaType: $mediaType, duration: $formattedDuration)';
}
