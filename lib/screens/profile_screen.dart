import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils.dart';
import 'phone_screen.dart';

const _names = {
  'password': 'Email & password',
  'google.com': 'Google',
  'phone': 'Phone',
};

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = AuthService.instance;
  late final TextEditingController _name =
  TextEditingController(text: _auth.user?.displayName ?? '');

  Future<bool> _do(Future<void> Function() fn, {String? ok}) async {
    final r = await run(context, fn, ok: ok);
    if (mounted) setState(() {});
    return r;
  }

  /// Asks the user to prove who they are before sensitive actions.
  Future<bool> _confirmIdentity() async {
    if (_auth.hasPassword) {
      final pw = await askText(context, 'Confirm it is you', 'Current password',
          obscure: true);
      if (pw == null || !mounted) return false;
      return run(context, () => _auth.reauthWithPassword(pw));
    }
    if (_auth.hasGoogle) {
      return run(context, _auth.reauthWithGoogle);
    }
    return true; // phone-only users: Firebase will ask for a fresh login if needed
  }

  Future<void> _changeEmail() async {
    final mail = await askText(context, 'Change email', 'New email');
    if (mail == null || !mail.contains('@') || !mounted) return;
    if (!await _confirmIdentity() || !mounted) return;
    await _do(() => _auth.changeEmail(mail),
        ok: 'Verification link sent to $mail. Your email changes after you click it.');
  }

  Future<void> _changePassword() async {
    final pw = await askText(context, 'Change password', 'New password',
        obscure: true);
    if (pw == null || pw.length < 6 || !mounted) {
      if (mounted && pw != null) snack(context, 'At least 6 characters');
      return;
    }
    if (!await _confirmIdentity() || !mounted) return;
    await _do(() => _auth.changePassword(pw), ok: 'Password changed');
  }

  Future<void> _linkEmail() async {
    final mail = await askText(context, 'Link email', 'Email');
    if (mail == null || !mail.contains('@') || !mounted) return;
    final pw = await askText(context, 'Link email', 'Password (6+ chars)',
        obscure: true);
    if (pw == null || !mounted) return;
    await _do(() => _auth.linkEmail(mail, pw), ok: 'Email linked');
  }

  Future<void> _unlink(String id) async {
    final ok = await confirm(context, 'Unlink ${_names[id] ?? id}?',
        'You will no longer be able to log in with it.',
        yes: 'Unlink');
    if (!ok || !mounted) return;
    await _do(() => _auth.unlink(id), ok: 'Unlinked');
  }

  Future<void> _delete() async {
    final ok = await confirm(context, 'Delete account?',
        'This permanently deletes your account and data.',
        yes: 'Delete');
    if (!ok || !mounted) return;
    if (!await _confirmIdentity() || !mounted) return;
    final done = await _do(_auth.deleteAccount, ok: 'Account deleted');
    if (done && mounted) Navigator.popUntil(context, (r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _auth.authChanges,
      builder: (context, snap) {
        final u = snap.data ?? _auth.user;
        if (u == null) return const Scaffold();
        final providers = u.providerData.map((p) => p.providerId).toList();
        final hasPass = providers.contains('password');

        return Scaffold(
          appBar: AppBar(title: const Text('My profile')),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: ListView(padding: const EdgeInsets.all(20), children: [
                const Text('Update name',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Row(children: [
                  Expanded(
                    child: TextField(
                        controller: _name,
                        decoration:
                        const InputDecoration(labelText: 'Display name')),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: () => _do(
                            () => _auth.updateName(_name.text.trim()),
                        ok: 'Name updated'),
                    child: const Text('Save'),
                  ),
                ]),
                const Divider(height: 32),
                const Text('Security',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                if (u.email != null)
                  ListTile(
                    leading: const Icon(Icons.email_outlined),
                    title: const Text('Change email'),
                    subtitle: Text(u.email!),
                    onTap: _changeEmail,
                  ),
                if (hasPass)
                  ListTile(
                    leading: const Icon(Icons.lock_outline),
                    title: const Text('Change password'),
                    onTap: _changePassword,
                  ),
                const Divider(height: 32),
                const Text('Linked accounts',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                for (final p in providers)
                  ListTile(
                    leading: const Icon(Icons.link),
                    title: Text(_names[p] ?? p),
                    trailing: providers.length > 1
                        ? TextButton(
                        onPressed: () => _unlink(p),
                        child: const Text('Unlink'))
                        : const Text('Only login method'),
                  ),
                if (!hasPass)
                  ListTile(
                    leading: const Icon(Icons.add_link),
                    title: const Text('Link email & password'),
                    onTap: _linkEmail,
                  ),
                if (!providers.contains('google.com'))
                  ListTile(
                    leading: const Icon(Icons.add_link),
                    title: const Text('Link Google'),
                    onTap: () => _do(_auth.linkGoogle, ok: 'Google linked'),
                  ),
                if (!providers.contains('phone'))
                  ListTile(
                    leading: const Icon(Icons.add_link),
                    title: const Text('Link phone number'),
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const PhoneScreen(link: true))),
                  ),
                const Divider(height: 32),
                ListTile(
                  leading: const Icon(Icons.delete_forever, color: Colors.red),
                  title: const Text('Delete account',
                      style: TextStyle(color: Colors.red)),
                  onTap: _delete,
                ),
              ]),
            ),
          ),
        );
      },
    );
  }
}