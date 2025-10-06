class User {
  final int id;
  final String phoneNumber;
  final String? name;
  final String? email;
  final UserRole role;
  final bool isActive;
  final DateTime createdAt;

  User({
    required this.id,
    required this.phoneNumber,
    this.name,
    this.email,
    required this.role,
    required this.isActive,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      phoneNumber: json['phone_number'],
      name: json['name'],
      email: json['email'],
      role: UserRole.fromString(json['role']),
      isActive: json['is_active'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone_number': phoneNumber,
      'name': name,
      'email': email,
      'role': role.value,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }

  User copyWith({
    int? id,
    String? phoneNumber,
    String? name,
    String? email,
    UserRole? role,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

enum UserRole {
  client('client'),
  service('service'),
  pvz('pvz'),
  admin('admin');

  const UserRole(this.value);
  final String value;

  static UserRole fromString(String value) {
    switch (value) {
      case 'client':
        return UserRole.client;
      case 'service':
        return UserRole.service;
      case 'pvz':
        return UserRole.pvz;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.client;
    }
  }

  String get displayName {
    switch (this) {
      case UserRole.client:
        return 'Клиент';
      case UserRole.service:
        return 'Сервис';
      case UserRole.pvz:
        return 'ПВЗ';
      case UserRole.admin:
        return 'Администратор';
    }
  }
}
