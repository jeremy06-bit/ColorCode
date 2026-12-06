import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../models/app_user_model.dart';
import '../services/account_access_service.dart';

class AccountAccessController extends ChangeNotifier {
  AccountAccessController(this._service) {
    _sub = _service.authChanges().listen(_onAuthChanged);
  }

  final AccountAccessService _service;
  late final StreamSubscription<User?> _sub;
  final _picker = ImagePicker();

  AppUserModel? user;
  bool loading = true;
  bool busy = false;
  String? error;
  String? info;
  String? blockedMessage; // shown on the login screen after a suspended/removed login
  XFile? pickedProfilePhoto;

  bool get isLoggedIn => user != null;
  bool get isAdmin => user?.isAdmin ?? false;

  Future<void> _onAuthChanged(User? fb) async {
    if (fb == null) {
      user = null;
      loading = false;
      notifyListeners();
      return;
    }
    try {
      final profile = await _service.fetchOrCreateProfile(fb);
      if (!profile.isActive) {
        final why = profile.statusReason.isEmpty ? '' : ' Reason: ${profile.statusReason}';
        blockedMessage = profile.status == 'deleted'
            ? 'This account has been removed by the Admin.$why'
            : 'This account is suspended.$why';
        user = null;
        await _service.logOut();
      } else {
        user = profile;
      }
    } catch (e) {
      user = null;
      error = 'Could not load your account: $e';
      await _service.logOut();
    }
    loading = false;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    busy = true;
    error = null;
    info = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on FirebaseAuthException catch (e) {
      error = e.message ?? e.code;
      return false;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<bool> register(String name, String email, String pw) =>
      _run(() => _service.register(name, email, pw));

  Future<bool> logIn(String email, String pw) {
    blockedMessage = null;
    return _run(() => _service.logIn(email, pw));
  }

  Future<void> logOut() => _service.logOut();

  Future<bool> resetPassword(String email) => _run(() => _service.resetPassword(email));

  // ---------- Manage Personal Profile ----------
  void clearProfileForm() {
    pickedProfilePhoto = null;
    error = null;
    info = null;
  }

  Future<void> pickProfilePhoto() async {
    final f = await _picker.pickImage(
        source: ImageSource.gallery, maxWidth: 800, imageQuality: 80);
    if (f != null) pickedProfilePhoto = f;
    notifyListeners();
  }

  Future<bool> saveProfile(String name) async {
    final u = user;
    if (u == null) return false;
    if (name.trim().isEmpty) {
      error = 'Name cannot be empty.';
      notifyListeners();
      return false;
    }
    final ok = await _run(() async {
      String? url;
      if (pickedProfilePhoto != null) {
        url = await _service.uploadProfilePhoto(pickedProfilePhoto!);
      }
      await _service.updateProfile(u.uid, name: name.trim(), photoUrl: url);
      user = await _service.reloadProfile();
    });
    if (ok) {
      pickedProfilePhoto = null;
      info = 'Profile saved.';
      notifyListeners();
    }
    return ok;
  }

  Future<bool> changeEmail(String newEmail, String currentPassword) async {
    if (newEmail.trim().isEmpty || currentPassword.isEmpty) {
      error = 'Enter the new email and your current password.';
      notifyListeners();
      return false;
    }
    final ok = await _run(() => _service.changeEmail(newEmail.trim(), currentPassword));
    if (ok) {
      info = 'Verification link sent to ${newEmail.trim()}. '
          'Your email changes after you open the link.';
      notifyListeners();
    }
    return ok;
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}