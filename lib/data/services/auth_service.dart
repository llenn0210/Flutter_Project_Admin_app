import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aquagas_dispatch/data/models/admin_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Sign in with email and password
  Future<AdminModel?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      if (credential.user == null) return null;

      // Fetch admin data from Firestore
      final doc = await _firestore
          .collection('admins')
          .doc(credential.user!.uid)
          .get();

      if (!doc.exists) {
        // Sign out if not an admin
        await _auth.signOut();
        throw Exception('Access denied. Not an admin account.');
      }

      return AdminModel.fromFirestore(doc);
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          throw Exception('No admin found with this email.');
        case 'wrong-password':
          throw Exception('Incorrect password.');
        case 'invalid-email':
          throw Exception('Invalid email address.');
        case 'user-disabled':
          throw Exception('This account has been disabled.');
        case 'too-many-requests':
          throw Exception('Too many attempts. Please try again later.');
        default:
          throw Exception('Login failed: ${e.message}');
      }
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Get admin data
  Future<AdminModel?> getAdminData(String uid) async {
    try {
      final doc = await _firestore
          .collection('admins')
          .doc(uid)
          .get();

      if (!doc.exists) return null;
      return AdminModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to fetch admin data: $e');
    }
  }

  // Create first admin account (run once during setup)
  Future<AdminModel> createAdmin({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final admin = AdminModel(
        uid: credential.user!.uid,
        name: name,
        email: email,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection('admins')
          .doc(credential.user!.uid)
          .set(admin.toFirestore());

      return admin;
    } on FirebaseAuthException catch (e) {
      throw Exception('Failed to create admin: ${e.message}');
    }
  }
}