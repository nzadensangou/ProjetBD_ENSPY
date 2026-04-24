class UserModel {
  final String id;
  final String name;
  final String phone;
  final String avatar;
  final String? photo;
  final bool online;
  final DateTime createdAt;
  final int? age;
  final String? email;
  final String? location;

  UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.avatar,
    this.photo,
    this.online = false,
    DateTime? createdAt,
    this.age,
    this.email,
    this.location,
  }) : createdAt = createdAt ?? DateTime.now();

  // Copy With
  UserModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? avatar,
    String? photo,
    bool? online,
    DateTime? createdAt,
    int? age,
    String? email,
    String? location,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      photo: photo ?? this.photo,
      online: online ?? this.online,
      createdAt: createdAt ?? this.createdAt,
      age: age ?? this.age,
      email: email ?? this.email,
      location: location ?? this.location,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'avatar': avatar,
      'photo': photo,
      'online': online,
      'createdAt': createdAt.toIso8601String(),
      'age': age,
      'email': email,
      'location': location,
    };
  }

  // Create from JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      avatar: json['avatar'] as String,
      photo: json['photo'] as String?,
      online: json['online'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      age: json['age'] as int?,
      email: json['email'] as String?,
      location: json['location'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          phone == other.phone;

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ phone.hashCode;

  @override
  String toString() => 'UserModel(id: $id, name: $name, online: $online)';
}
