import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:jobstags/models/user_model.dart';
import '../models/posts_model.dart';

class FireStoreServices {
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;

  // creating new user in the database
  Future<DocumentReference> createUser(UsersModel model) async {
    try {
      DocumentReference<Map<String, dynamic>> documentReference =
      await _firebaseFirestore.collection('users').add(model.toMap());
      return documentReference;
    } on FirebaseException catch (e) {
      throw Exception(e.code);
    }
  }

  // getting specific user info
  Future<DocumentSnapshot> getUser(String id) async {
    try {
      DocumentSnapshot<Map<String, dynamic>> documentSnapshot =
      (await _firebaseFirestore.collection('users').doc(id).get());
      return documentSnapshot;
    } on FirebaseException catch (e) {
      throw Exception(e.code);
    }
  }

  // update current user data
  Future updateUser(UsersModel model, String id) async {
    try {
      final documentSnapshot = (await _firebaseFirestore
          .collection('users')
          .doc(id)
          .update(model.toMap()));
      return documentSnapshot;
    } on FirebaseException catch (e) {
      throw Exception(e.code);
    }
  }

}
