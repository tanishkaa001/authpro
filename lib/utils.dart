import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

String friendlyError(Object e) {
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return 'Wrong email or password, or no account found.';
      case 'email-already-in-use':
        return 'This email is already registered. Please log in.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-phone-number':
        return 'Invalid phone number. Use the format +91XXXXXXXXXX.';
      case 'invalid-verification-code':
        return 'Wrong OTP code. Try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a while and try again.';
      case 'requires-recent-login':
        return 'For security, log out, log in again, then retry.';
      case 'credential-already-in-use':
      case 'account-exists-with-different-credential':
        return 'That account already belongs to another user.';
      case 'provider-already-linked':
        return 'That method is already linked.';
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
        return 'Sign-in was cancelled.';
      default:
        return e.message ?? e.code;
    }
  }
  return e.toString();
}

void snack(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

/// Runs an action, shows errors or a success message. Returns true on success.
Future<bool> run(BuildContext c, Future<void> Function() fn, {String? ok}) async {
  try {
    await fn();
    if (ok != null && c.mounted) snack(c, ok);
    return true;
  } catch (e) {
    if (c.mounted) snack(c, friendlyError(e));
    return false;
  }
}

Future<bool> confirm(BuildContext c, String title, String msg,
    {String yes = 'Yes'}) async {
  final r = await showDialog<bool>(
    context: c,
    builder: (d) => AlertDialog(
      title: Text(title),
      content: Text(msg),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Cancel')),
        FilledButton(
            onPressed: () => Navigator.pop(d, true), child: Text(yes)),
      ],
    ),
  );
  return r ?? false;
}

Future<String?> askText(BuildContext c, String title, String label,
    {bool obscure = false}) {
  final ctrl = TextEditingController();
  return showDialog<String>(
    context: c,
    builder: (d) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: ctrl,
        obscureText: obscure,
        autofocus: true,
        decoration: InputDecoration(labelText: label),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(d), child: const Text('Cancel')),
        FilledButton(
            onPressed: () =>
                Navigator.pop(d, obscure ? ctrl.text : ctrl.text.trim()),
            child: const Text('OK')),
      ],
    ),
  );
}