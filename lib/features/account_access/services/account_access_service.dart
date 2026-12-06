import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/services/cloudinary_service.dart';
import '../models/app_user_model.dart';

class AccountAccessService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  Stream<User?> authChanges() => _auth.authStateChanges();

  Future<AppUserModel> fetchOrCreateProfile(User u) async {
    final ref = _db.collection('users').doc(u.uid);
    final snap = await ref.get();
    if (snap.exists) {
      final data = snap.data()!;
      final m = AppUserModel.fromMap(u.uid, data);
      final authEmail = u.email ?? '';
      // Keep the stored email in sync after a verified email change.
      if (m.isActive && authEmail.isNotEmpty && authEmail != m.email) {
        await ref.update({'email': authEmail});
        return AppUserModel.fromMap(u.uid, {...data, 'email': authEmail});
      }
      return m;
    }
    final m = AppUserModel(
        uid: u.uid, name: u.displayName ?? '', email: u.email ?? '', role: 'user');
    await ref.set({...m.toMap(), 'createdAt': FieldValue.serverTimestamp()});
    return m;
  }

  Future<AppUserModel?> reloadProfile() async {
    final u = _auth.currentUser;
    return u == null ? null : fetchOrCreateProfile(u);
  }

  // ---------- Register Account ----------
  Future<void> register(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    await cred.user!.updateDisplayName(name);
    await _db.collection('users').doc(cred.user!.uid).set({
      'name': name,
      'email': email,
      'role': 'user',
      'status': 'active',
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await cred.user!.sendEmailVerification();
  }

  // ---------- Log In / Log Out / Reset Password ----------
  Future<void> logIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> logOut() => _auth.signOut();

  Future<void> resetPassword(String email) => _auth.sendPasswordResetEmail(email: email);

  // ---------- Manage Personal Profile ----------
  Future<String> uploadProfilePhoto(XFile file) =>
      CloudinaryService.instance.uploadImage(file, folder: 'colorcode/profiles');

  Future<void> updateProfile(String uid, {required String name, String? photoUrl}) async {
    await _db.collection('users').doc(uid).update({
      'name': name,
      if (photoUrl != null) 'photoUrl': photoUrl,
    });
    await _auth.currentUser?.updateDisplayName(name);
  }

  /// Sends a verification link to the NEW address. The email only changes after the link is opened.
  Future<void> changeEmail(String newEmail, String currentPassword) async {
    final u = _auth.currentUser;
    if (u == null || u.email == null) throw StateError('Not signed in');
    final cred = EmailAuthProvider.credential(email: u.email!, password: currentPassword);
    await u.reauthenticateWithCredential(cred);
    await u.verifyBeforeUpdateEmail(newEmail);
  }
}