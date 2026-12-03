import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthService {
  AuthService._();
  static final instance = AuthService._();

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  User? get user => _auth.currentUser;
  Stream<User?> get authChanges => _auth.userChanges();

  bool _has(String id) =>
      user?.providerData.any((p) => p.providerId == id) ?? false;
  bool get hasPassword => _has('password');
  bool get hasGoogle => _has('google.com');

  // ---------- Firestore profile ----------
  Future<void> saveUser(User u) {
    return _db.collection('users').doc(u.uid).set({
      'uid': u.uid,
      'email': u.email,
      'phone': u.phoneNumber,
      'name': u.displayName,
      'providers': u.providerData.map((p) => p.providerId).toList(),
      'createdAt': u.metadata.creationTime,
      'lastLogin': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // ---------- Email & password ----------
  Future<void> signUp(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    await cred.user!.updateDisplayName(name);
    await cred.user!.sendEmailVerification();
    await cred.user!.reload();
    await saveUser(_auth.currentUser!);
  }

  Future<void> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
        email: email, password: password);
    await saveUser(cred.user!);
  }

  Future<void> forgotPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  // ---------- Google ----------
  GoogleAuthProvider _google() =>
      GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'});

  Future<void> signInWithGoogle() async {
    final cred = kIsWeb
        ? await _auth.signInWithPopup(_google())
        : await _auth.signInWithProvider(_google());
    await saveUser(cred.user!);
  }

  // ---------- Phone OTP ----------
  ConfirmationResult? _webConfirmation; // web
  String? _verificationId; // android / ios
  int? _resendToken;

  /// Sends the OTP. [link] = true attaches the phone to the logged-in user.
  Future<void> sendOtp(String phone, {bool link = false}) async {
    if (kIsWeb) {
      _webConfirmation = link
          ? await user!.linkWithPhoneNumber(phone)
          : await _auth.signInWithPhoneNumber(phone);
      return;
    }
    final done = Completer<void>();
    await _auth.verifyPhoneNumber(
      phoneNumber: phone,
      forceResendingToken: _resendToken,
      verificationCompleted: (cred) async {
        try {
          await _finishPhone(cred, link);
        } catch (_) {}
        if (!done.isCompleted) done.complete();
      },
      verificationFailed: (e) {
        if (!done.isCompleted) done.completeError(e);
      },
      codeSent: (id, token) {
        _verificationId = id;
        _resendToken = token;
        if (!done.isCompleted) done.complete();
      },
      codeAutoRetrievalTimeout: (id) => _verificationId = id,
    );
    return done.future;
  }

  Future<void> verifyOtp(String code, {bool link = false}) async {
    if (kIsWeb) {
      final res = await _webConfirmation!.confirm(code);
      await saveUser(res.user ?? user!);
      return;
    }
    final cred = PhoneAuthProvider.credential(
        verificationId: _verificationId!, smsCode: code);
    await _finishPhone(cred, link);
  }

  Future<void> _finishPhone(PhoneAuthCredential cred, bool link) async {
    final res = link
        ? await user!.linkWithCredential(cred)
        : await _auth.signInWithCredential(cred);
    await saveUser(res.user!);
  }

  // ---------- Profile management ----------
  Future<void> updateName(String name) async {
    await user!.updateDisplayName(name);
    await user!.reload();
    await saveUser(_auth.currentUser!);
  }

  /// Firebase emails a link to the NEW address; email changes after the click.
  Future<void> changeEmail(String newEmail) =>
      user!.verifyBeforeUpdateEmail(newEmail);

  Future<void> changePassword(String newPass) => user!.updatePassword(newPass);

  // ---------- Linking / unlinking ----------
  Future<void> linkEmail(String email, String password) async {
    final cred = await user!.linkWithCredential(
        EmailAuthProvider.credential(email: email, password: password));
    await cred.user!.sendEmailVerification();
    await saveUser(cred.user!);
  }

  Future<void> linkGoogle() async {
    final cred = kIsWeb
        ? await user!.linkWithPopup(_google())
        : await user!.linkWithProvider(_google());
    await saveUser(cred.user!);
  }

  Future<void> unlink(String providerId) async {
    await user!.unlink(providerId);
    await user!.reload();
    await saveUser(_auth.currentUser!);
  }

  // ---------- Re-authentication (needed for sensitive actions) ----------
  Future<void> reauthWithPassword(String password) =>
      user!.reauthenticateWithCredential(EmailAuthProvider.credential(
          email: user!.email!, password: password));

  Future<void> reauthWithGoogle() async {
    if (kIsWeb) {
      await user!.reauthenticateWithPopup(_google());
    } else {
      await user!.reauthenticateWithProvider(_google());
    }
  }

  // ---------- Delete account ----------
  Future<void> deleteAccount() async {
    final u = user!;
    await _db.collection('users').doc(u.uid).delete();
    try {
      await u.delete();
    } on FirebaseAuthException {
      await saveUser(u); // restore the profile if deleting the login failed
      rethrow;
    }
  }

  // ---------- Roles (custom claims) ----------
  Future<String> getRole({bool refresh = false}) async {
    final t = await user!.getIdTokenResult(refresh);
    return (t.claims?['role'] as String?) ?? 'user';
  }

  Future<void> logout() => _auth.signOut();
}