import 'package:cloud_firestore/cloud_firestore.dart';

class UserRoles {
  UserRoles._();

  static const String customer = 'customer';
  static const String provider = 'provider';
}

class UserModel {
  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.roles,
    required this.activeRole,
    this.createdAt,
  });

  final String uid;
  final String name;
  final String email;
  final List<String> roles;
  final String activeRole;
  final DateTime? createdAt;

  bool get isProviderMode => activeRole == UserRoles.provider;
  bool get hasProviderRole => roles.contains(UserRoles.provider);

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    final rawRoles = map['roles'];
    final parsedRoles = rawRoles is Iterable
        ? rawRoles.map((e) => e.toString()).toList()
        : <String>[UserRoles.customer];

    if (!parsedRoles.contains(UserRoles.customer)) {
      parsedRoles.insert(0, UserRoles.customer);
    }

    final rawActiveRole = map['activeRole']?.toString() ?? UserRoles.customer;
    final safeActiveRole =
        (rawActiveRole == UserRoles.provider || rawActiveRole == UserRoles.customer)
            ? rawActiveRole
            : UserRoles.customer;

    DateTime? parsedCreatedAt;
    final rawCreatedAt = map['createdAt'];
    if (rawCreatedAt is Timestamp) {
      parsedCreatedAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      parsedCreatedAt = rawCreatedAt;
    }

    return UserModel(
      uid: uid,
      name: map['name']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      roles: parsedRoles,
      activeRole: safeActiveRole,
      createdAt: parsedCreatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'uid': uid,
      'name': name,
      'email': email,
      'roles': roles,
      'activeRole': activeRole,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    List<String>? roles,
    String? activeRole,
    DateTime? createdAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      roles: roles ?? this.roles,
      activeRole: activeRole ?? this.activeRole,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
