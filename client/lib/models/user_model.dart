class User {
  final int? id; // Database ID (from MySQL nira_users table)
  final String username; // username in database
  final String? phoneNumber; // phone_number in database (nullable)
  final String? profilePictureUrl; // profile_picture_path in database (nullable)
  final Role? role; // role object (from role_id foreign key)
  final String status; // status in database (ACTIVE/DISABLED)
  final DateTime? createdAt; // created_at in database
  final DateTime? deletedAt; // deleted_at in database (for soft delete)

  User({
    this.id,
    required this.username,
    this.phoneNumber,
    this.profilePictureUrl,
    this.role,
    required this.status,
    this.createdAt,
    this.deletedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] != null ? int.tryParse(json['id'].toString()) : null,
      username: json['username'] ?? '',
      phoneNumber: json['phoneNumber'] ?? 
                   json['phone_number'],
      profilePictureUrl: json['profilePictureUrl'] ?? 
                        json['profilePicturePath'] ??
                        json['profile_picture_path'],
      role: json['role'] != null ? Role.fromJson(json['role']) : null,
      status: json['status'] ?? 'ACTIVE',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : json['created_at'] != null
              ? DateTime.parse(json['created_at'])
              : null,
      deletedAt: json['deletedAt'] != null
          ? DateTime.parse(json['deletedAt'])
          : json['deleted_at'] != null
              ? DateTime.parse(json['deleted_at'])
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'username': username,
      if (phoneNumber != null) 'phoneNumber': phoneNumber,
      if (profilePictureUrl != null) 'profilePictureUrl': profilePictureUrl,
      if (role != null) 'role': role?.toJson(),
      'status': status,
    };
  }
}

class Role {
  final String id;
  final String name;
  final String? description;

  Role({
    required this.id,
    required this.name,
    this.description,
  });

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      name: json['name'] ?? '',
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }
}
