import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Handles Firebase Email/Password authentication and checks the `admins`
/// collection in Firestore.
class AuthService {
  AuthService({required this.firebaseReady});

  final bool firebaseReady;

  bool get _canUseAuth => firebaseReady && Firebase.apps.isNotEmpty;

  User? get currentUser =>
      _canUseAuth ? FirebaseAuth.instance.currentUser : null;

  /// Signs in with email & password and verifies the user exists in `admins`.
  Future<bool> signInAdmin({
    required String email,
    required String password,
  }) async {
    if (!_canUseAuth) {
      throw StateError('Firebase is not configured yet.');
    }

    final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) return false;

    final allowed = await isUserAdmin(user.uid);
    if (!allowed) {
      await FirebaseAuth.instance.signOut();
      return false;
    }
    return true;
  }

  /// Checks `admins/{uid}` first, or a query where `uid == user.uid`.
  Future<bool> isUserAdmin(String uid) async {
    if (!_canUseAuth) return false;

    final admins = FirebaseFirestore.instance.collection('admins');
    final directDoc = await admins.doc(uid).get();
    if (directDoc.exists) return true;

    final query = await admins.where('uid', isEqualTo: uid).limit(1).get();
    return query.docs.isNotEmpty;
  }

  Future<void> signOut() async {
    if (!_canUseAuth) return;
    await FirebaseAuth.instance.signOut();
  }
}
