class StatusMedia {
  final String url;
  final String type; // "image" or "video"

  StatusMedia({required this.url, required this.type});

  Map<String, dynamic> toJson() {
    return {'url': url, 'type': type};
  }

  factory StatusMedia.fromJson(Map<String, dynamic> json) {
    return StatusMedia(
      url: json['url'] as String,
      type: json['type'] as String,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StatusMedia &&
          runtimeType == other.runtimeType &&
          url == other.url;

  @override
  int get hashCode => url.hashCode;
}

class StatusModel {
  final String id;
  final String userId; // who posted it
  final StatusMedia? media;
  final String caption;
  final DateTime createdAt;

  StatusModel({
    required this.id,
    required this.userId,
    this.media,
    this.caption = "",
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Check if status is expired (48 hours)
  bool get isExpired {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    return difference.inHours > 48;
  }

  // Get hours remaining
  double get hoursRemaining {
    if (isExpired) return 0;
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    final hours = 48 - difference.inHours;
    final remainingMinutes = 60 - difference.inMinutes % 60;
    return hours + (remainingMinutes / 60);
  }

  // Copy With
  StatusModel copyWith({
    String? id,
    String? userId,
    StatusMedia? media,
    String? caption,
    DateTime? createdAt,
  }) {
    return StatusModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      media: media ?? this.media,
      caption: caption ?? this.caption,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'media': media?.toJson(),
      'caption': caption,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Create from JSON
  factory StatusModel.fromJson(Map<String, dynamic> json) {
    return StatusModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      media: json['media'] != null
          ? StatusMedia.fromJson(json['media'] as Map<String, dynamic>)
          : null,
      caption: json['caption'] as String? ?? "",
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StatusModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'StatusModel(id: $id, userId: $userId, expired: $isExpired, hours: ${hoursRemaining.toStringAsFixed(1)})';
}
