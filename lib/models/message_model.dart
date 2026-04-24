class MessageModel {
  final int id;
  final String from; // userId or "me"
  final String text;
  final DateTime timestamp;
  final bool read;

  MessageModel({
    required this.id,
    required this.from,
    required this.text,
    required this.timestamp,
    this.read = false,
  });

  // Copy With
  MessageModel copyWith({
    int? id,
    String? from,
    String? text,
    DateTime? timestamp,
    bool? read,
  }) {
    return MessageModel(
      id: id ?? this.id,
      from: from ?? this.from,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      read: read ?? this.read,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'from': from,
      'text': text,
      'timestamp': timestamp.toIso8601String(),
      'read': read,
    };
  }

  // Create from JSON
  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as int,
      from: json['from'] as String,
      text: json['text'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      read: json['read'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MessageModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          from == other.from;

  @override
  int get hashCode => id.hashCode ^ from.hashCode;

  @override
  String toString() =>
      'MessageModel(id: $id, from: $from, text: ${text.length} chars, read: $read)';
}
