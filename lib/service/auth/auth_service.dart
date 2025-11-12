import 'package:firebase_auth/firebase_auth.dart';
import 'package:networksociety/service/data/firestore_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? getCurrentUser() => _auth.currentUser;
  String getCurrentUid() => _auth.currentUser!.uid;

  Future<UserCredential> register(String email, String password) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.code);
    }
  }

  Future<UserCredential> login(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.code);
    }
  }

  Future<void> logOut() async {
    await _auth.signOut();
  }

  // delete user
  Future<void> deleteAccount() async {
    User? user = getCurrentUser();

    if (user != null) {
      // delete user's data from firestore
      await FirestoreService().deleteUserInfoFromFirebase(user.uid);

      // delete the user's auth record
      await user.delete();
    }
  }
}
