import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  // FirebaseAuth ka instance
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Firestore ka instance (user data store karne ke liye)
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ================= SIGN UP =================
  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      // 1️⃣ Firebase me user create kar rahe hain
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      // 2️⃣ Firestore me extra user data store kar rahe hain
      await _firestore.collection("users").doc(userCredential.user!.uid).set({
        "name": name,
        "email": email,
        "createdAt": DateTime.now(),
      });

      return null; // null matlab success
    } on FirebaseAuthException catch (e) {
      return e.message; // agar error aaya to message return
    }
  }

  // ================= LOGIN =================
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  // ================= LOGOUT =================
  Future<void> logout() async {
    await _auth.signOut();
  }

  // ================= CURRENT USER =================
  User? get currentUser => _auth.currentUser;
}
