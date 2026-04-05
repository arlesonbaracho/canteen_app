import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/src/widgets/framework.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signUp(String email, String password, String role) async {
    final uc = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    await _db.collection('users').doc(uc.user!.uid).set({
      'email': email,
      'role': role,
    });
    return uc;
  }

  Future<UserCredential> signIn(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() => _auth.signOut();

  Future<String?> getUserRole(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.exists ? doc['role'] as String? : null;
  }

  User? get currentUser => _auth.currentUser;

  Future<void> login(String text, String text2, String papel, BuildContext context) async {}
}
