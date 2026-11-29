import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class UserService {
  UserService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  Future<void> createUserProfile({
    required String uid,
    required String name,
    required String email,
  }) async {
    final user = UserModel(
      uid: uid,
      name: name.trim(),
      email: email.trim(),
      roles: const <String>[UserRoles.customer],
      activeRole: UserRoles.customer,
    );

    await _usersRef.doc(uid).set(user.toMap());
  }

  Future<UserModel?> getUserProfile(String uid) async {
    final snapshot = await _usersRef.doc(uid).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) {
      return null;
    }
    return UserModel.fromMap(data, snapshot.id);
  }

  Stream<UserModel?> watchUserProfile(String uid) {
    return _usersRef.doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (!snapshot.exists || data == null) {
        return null;
      }
      return UserModel.fromMap(data, snapshot.id);
    });
  }

  Future<void> updateUserProfile({
    required String uid,
    required String name,
  }) async {
    await _usersRef.doc(uid).update(<String, dynamic>{
      'name': name.trim(),
    });
  }

  Future<void> switchActiveRole({
    required String uid,
    required String targetRole,
  }) async {
    if (targetRole != UserRoles.customer && targetRole != UserRoles.provider) {
      throw ArgumentError('Unsupported role: $targetRole');
    }

    final updates = <String, dynamic>{
      'activeRole': targetRole,
    };
    if (targetRole == UserRoles.provider) {
      updates['roles'] = FieldValue.arrayUnion(<String>[UserRoles.provider]);
    }

    await _usersRef.doc(uid).update(updates);
  }
}
