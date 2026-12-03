import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils.dart';
import 'phone_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _auth = AuthService.instance;
  final _form = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final pass = TextEditingController();
  bool isSignup = false, hidePass = true, busy = false;

  Future<void> _go(Future<void> Function() fn) async {
    setState(() => busy = true);
    await run(context, fn);
    if (mounted) setState(() => busy = false);
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    _go(() => isSignup
        ? _auth.signUp(name.text.trim(), email.text.trim(), pass.text)
        : _auth.login(email.text.trim(), pass.text));
  }

  Future<void> _forgot() async {
    final mail = await askText(context, 'Forgot password', 'Your email');
    if (mail == null || mail.isEmpty || !mounted) return;
    await run(context, () => _auth.forgotPassword(mail),
        ok: 'Reset link sent. Check your email.');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isSignup,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => isSignup = false);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isSignup ? 'Create account' : 'Login'),
          leading: isSignup
              ? IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => setState(() => isSignup = false))
              : null,
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _form,
              child: ListView(padding: const EdgeInsets.all(20), children: [
                if (isSignup)
                  TextFormField(
                    controller: name,
                    decoration: const InputDecoration(labelText: 'Name'),
                    validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
                  ),
                TextFormField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Enter a valid email'
                      : null,
                ),
                TextFormField(
                  controller: pass,
                  obscureText: hidePass,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    suffixIcon: IconButton(
                      icon: Icon(
                          hidePass ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => hidePass = !hidePass),
                    ),
                  ),
                  validator: (v) => (v == null || v.length < 6)
                      ? 'At least 6 characters'
                      : null,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: busy ? null : _submit,
                  child: busy
                      ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(isSignup ? 'Sign up' : 'Login'),
                ),
                TextButton(
                  onPressed: () => setState(() => isSignup = !isSignup),
                  child: Text(isSignup
                      ? 'Have an account? Login'
                      : 'No account? Sign up'),
                ),
                if (!isSignup)
                  TextButton(
                      onPressed: _forgot,
                      child: const Text('Forgot password?')),
                const Divider(height: 32),
                OutlinedButton.icon(
                  icon: const Icon(Icons.g_mobiledata, size: 30),
                  label: const Text('Continue with Google'),
                  onPressed: busy ? null : () => _go(_auth.signInWithGoogle),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.phone_android),
                  label: const Text('Continue with Phone'),
                  onPressed: busy
                      ? null
                      : () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const PhoneScreen())),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}