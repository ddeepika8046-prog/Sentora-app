import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthDbService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await cred.user?.updateDisplayName(name.trim());
    await saveUserProgress(
      uid: cred.user!.uid,
      data: {
        'userName': name.trim(),
        'userEmail': email.trim(),
        'xp': 0,
        'streakDays': 1,
        'completedLessonIds': <String>[],
        'masteredWordIds': <String>[],
        'favoriteWordIds': <String>[],
        'bookmarkedLessonIds': <String>[],
      },
    );
    return cred;
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> saveUserProgress({
    required String uid,
    required Map<String, dynamic> data,
  }) {
    return _db.collection('users').doc(uid).set(data, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> loadUserProgress(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.data();
  }
}
