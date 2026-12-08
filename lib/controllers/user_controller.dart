import 'package:cloud_firestore/cloud_firestore.dart';

class UserController {
  CollectionReference<Map<String, dynamic>> get _users =>
      FirebaseFirestore.instance.collection('users');

  Stream<List<Map<String, dynamic>>> streamUsers() {
    return _users.orderBy('createdAt', descending: true).snapshots().map(
      (snapshot) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'id': doc.id,
            'name': data['name']?.toString() ?? '',
            'description': data['description']?.toString() ?? '',
            'createdAt': data['createdAt']?.toString() ?? '',
          };
        }).toList();
      },
    );
  }

  Future<void> createUsers(String name, String description) async {
    await _users.add({
      'name': name,
      'description': description,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> updateUsers(String id, String name, String description) async {
    await _users.doc(id).update({
      'name': name,
      'description': description,
    });
  }

  Future<void> deleteUsers(String id) async {
    await _users.doc(id).delete();
  }
}
