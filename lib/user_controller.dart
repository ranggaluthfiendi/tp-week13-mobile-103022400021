import 'package:cloud_firestore/cloud_firestore.dart';

class UserController {
  UserController({this.firestore});
  final FirebaseFirestore? firestore;

  CollectionReference<Map<String, dynamic>> get users =>
      (firestore ?? FirebaseFirestore.instance).collection('users');

  // Nama method mengikuti ketentuan tugas.
  // ignore: non_constant_identifier_names
  Stream<QuerySnapshot<Map<String, dynamic>>> StreamUsers() {
    return users.orderBy('createdAt', descending: true).snapshots();
  }

  Future<void> createUsers(String name, String description) async {
    await users.add({
      'name': name.trim(),
      'description': description.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
