import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/services/storage_service.dart';
import '../domain/auth.dart';

enum OtpResult { ok, wrong, expired }

/// Holds the logged-in user and the phone/OTP flow.
/// (OTP is generated locally and delivered as an in-app + system notification
///  so the whole flow can be demoed without an SMS gateway.)
class SessionController extends ChangeNotifier {
  SessionController(this._repo, this._storage);
  final AuthRepository _repo;
  final StorageService _storage;

  AppUser? user;
  String? pendingPhone;
  String? _otp;
  DateTime? _otpAt;

  /// Called whenever the active account changes (login / logout) so that
  /// every per-user controller can reload its data.
  void Function(AppUser? user, bool isNew)? onSessionChanged;

  bool get loggedIn => user != null;
  bool get onboardingSeen => _repo.onboardingSeen;
  Future<void> markOnboardingSeen() => _repo.setOnboardingSeen();

  void restore() {
    final uid = _repo.sessionUid;
    if (uid == null) return;
    final u = _repo.findUser(uid);
    if (u != null) {
      user = u;
      _storage.uid = u.id;
    }
  }

  /// Generates a code and returns it (the caller shows it as a notification).
  String sendOtp(String phone) {
    pendingPhone = phone;
    _otp = (1000 + Random().nextInt(9000)).toString();
    _otpAt = DateTime.now();
    return _otp!;
  }

  bool get pendingUserExists => pendingPhone != null && _repo.findUser(pendingPhone!) != null;

  OtpResult verifyOtp(String code) {
    if (_otp == null || _otpAt == null) return OtpResult.expired;
    if (DateTime.now().difference(_otpAt!).inMinutes >= 5) return OtpResult.expired;
    return code == _otp ? OtpResult.ok : OtpResult.wrong;
  }

  /// Existing account → logs in. Returns false if the number is new
  /// (the register-profile screen must be shown).
  Future<bool> loginPendingIfExists() async {
    final phone = pendingPhone;
    if (phone == null) return false;
    final u = _repo.findUser(phone);
    if (u == null) return false;
    await _enter(u, isNew: false);
    return true;
  }

  Future<void> register({required String name, String email = ''}) async {
    final phone = pendingPhone!;
    final u = AppUser(
      id: phone,
      name: name.trim(),
      phone: phone,
      email: email.trim(),
      createdAt: DateTime.now(),
    );
    await _repo.saveUser(u);
    await _enter(u, isNew: true);
  }

  Future<void> socialLogin(String provider) async {
    final id = '${provider}_demo';
    var u = _repo.findUser(id);
    final isNew = u == null;
    u ??= AppUser(
      id: id,
      name: provider == 'google' ? 'Google User' : 'Apple User',
      phone: '',
      provider: provider,
      createdAt: DateTime.now(),
    );
    if (isNew) await _repo.saveUser(u);
    await _enter(u, isNew: isNew);
  }

  Future<void> updateProfile({String? name, String? email}) async {
    if (user == null) return;
    user = user!.copyWith(name: name, email: email);
    await _repo.saveUser(user!);
    notifyListeners();
  }

  Future<void> _enter(AppUser u, {required bool isNew}) async {
    _storage.uid = u.id;
    await _repo.setSession(u.id);
    user = u;
    onSessionChanged?.call(u, isNew);
    notifyListeners();
  }

  Future<void> logout() async {
    await _repo.setSession(null);
    user = null;
    _storage.uid = 'guest';
    onSessionChanged?.call(null, false);
    notifyListeners();
  }
}
