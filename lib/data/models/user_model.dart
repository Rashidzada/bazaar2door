class UserModel {
  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final String? phone;
  final String? address;
  final String role;
  final DateTime? createdAt;
  final bool synced;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    this.phone,
    this.address,
    this.role = 'customer',
    this.createdAt,
    this.synced = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password_hash': passwordHash,
      'phone': phone,
      'address': address,
      'role': role,
      'created_at': createdAt?.toIso8601String(),
      'synced': synced ? 1 : 0,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      passwordHash: map['password_hash'] as String,
      phone: map['phone'] as String?,
      address: map['address'] as String?,
      role: map['role'] as String? ?? 'customer',
      createdAt: map['created_at'] != null ? DateTime.tryParse(map['created_at'] as String) : null,
      synced: (map['synced'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'role': role,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  factory UserModel.fromFirestore(Map<String, dynamic> map, String uid) {
    return UserModel(
      id: uid,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      passwordHash: map['passwordHash'] as String? ?? '',
      phone: map['phone'] as String?,
      address: map['address'] as String?,
      role: map['role'] as String? ?? 'customer',
      createdAt: map['createdAt'] != null ? DateTime.tryParse(map['createdAt'] as String) : null,
      synced: true,
    );
  }

  UserModel copyWith({
    String? name,
    String? phone,
    String? address,
    String? role,
    bool? synced,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      passwordHash: passwordHash,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      role: role ?? this.role,
      createdAt: createdAt,
      synced: synced ?? this.synced,
    );
  }
}
