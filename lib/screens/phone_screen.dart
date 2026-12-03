import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils.dart';

class PhoneScreen extends StatefulWidget {
  /// true = attach the phone to the logged-in account (from Profile)
  final bool link;
  const PhoneScreen({super.key, this.link = false});
  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  final _auth = AuthService.instance;
  final phone = TextEditingController();
  final otp = TextEditingController();
  bool codeSent = false, busy = false;

  Future<void> _send() async {
    final number = phone.text.replaceAll(' ', '');
    if (!number.startsWith('+') || number.length < 8) {
      snack(context, 'Enter the number with country code, e.g. +919999999999');
      return;
    }
    setState(() => busy = true);
    final ok = await run(context, () => _auth.sendOtp(number, link: widget.link),
        ok: 'OTP sent');
    if (!mounted) return;
    setState(() {
      busy = false;
      codeSent = ok;
    });
  }

  Future<void> _verify() async {
    if (otp.text.trim().length < 6) {
      snack(context, 'Enter the 6-digit code');
      return;
    }
    setState(() => busy = true);
    final ok = await run(
        context, () => _auth.verifyOtp(otp.text.trim(), link: widget.link),
        ok: widget.link ? 'Phone linked' : null);
    if (!mounted) return;
    setState(() => busy = false);
    if (ok) {
      if (widget.link) {
        Navigator.pop(context);
      } else {
        Navigator.popUntil(context, (r) => r.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.link ? 'Link phone number' : 'Phone login')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ListView(padding: const EdgeInsets.all(20), children: [
            TextField(
              controller: phone,
              enabled: !codeSent,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                  labelText: 'Phone number',
                  hintText: '+919999999999',
                  helperText: 'Include the country code'),
            ),
            const SizedBox(height: 16),
            if (!codeSent)
              FilledButton(
                  onPressed: busy ? null : _send,
                  child: const Text('Send OTP'))
            else ...[
              TextField(
                controller: otp,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(labelText: 'Enter 6-digit OTP'),
              ),
              FilledButton(
                  onPressed: busy ? null : _verify,
                  child: const Text('Verify')),
              TextButton(
                  onPressed: busy ? null : _send,
                  child: const Text('Resend code')),
              TextButton(
                  onPressed: () => setState(() => codeSent = false),
                  child: const Text('Change number')),
            ],
          ]),
        ),
      ),
    );
  }
}