class GroupModel {
  final String id;
  final String name;
  final String adminId; // userId or "me"
  final List<String> members; // List of userIds
  final String? avatar;
  final DateTime createdAt;

  GroupModel({
    required this.id,
    required this.name,
    required this.adminId,
    this.members = const [],
    this.avatar,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Get all member count (including admin as "me")
  int get memberCount => members.length + 1;

  // Check if user is admin
  bool isAdmin(String userId) => adminId == userId;

  // Check if user is member
  bool isMember(String userId) => userId == "me" || members.contains(userId);

  // Add member
  GroupModel addMember(String userId) {
    if (members.contains(userId)) return this;
    return copyWith(members: [...members, userId]);
  }

  // Remove member
  GroupModel removeMember(String userId) {
    return copyWith(members: members.where((m) => m != userId).toList());
  }

  // Copy With
  GroupModel copyWith({
    String? id,
    String? name,
    String? adminId,
    List<String>? members,
    String? avatar,
    DateTime? createdAt,
  }) {
    return GroupModel(
      id: id ?? this.id,
      name: name ?? this.name,
      adminId: adminId ?? this.adminId,
      members: members ?? this.members,
      avatar: avatar ?? this.avatar,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'adminId': adminId,
      'members': members,
      'avatar': avatar,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Create from JSON
  factory GroupModel.fromJson(Map<String, dynamic> json) {
    return GroupModel(
      id: json['id'] as String,
      name: json['name'] as String,
      adminId: json['adminId'] as String,
      members: List<String>.from(json['members'] as List? ?? []),
      avatar: json['avatar'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GroupModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'GroupModel(id: $id, name: $name, members: $memberCount, admin: $adminId)';
}
