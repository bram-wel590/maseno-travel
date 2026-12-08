// Keep compatibility with Flutter SDKs that do not include material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _primaryEmail = 'bramwelimberi@gmail.com';

class EmailAuthPage extends StatefulWidget {
  const EmailAuthPage({super.key});

  @override
  State<EmailAuthPage> createState() => _EmailAuthPageState();
}

class _EmailAuthPageState extends State<EmailAuthPage> {
  final _emailController = TextEditingController(text: _primaryEmail);
  final _codeController = TextEditingController();
  bool _codeSent = false;
  bool _working = false;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  String? _emailAddress() {
    final email = _emailController.text.trim();
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email) ? email : null;
  }

  Future<void> _sendCode() async {
    final email = _emailAddress();
    if (email == null) {
      _showMessage('Enter a valid email address.');
      return;
    }

    setState(() => _working = true);
    try {
      await Supabase.instance.client.auth.signInWithOtp(email: email);
      if (mounted) setState(() => _codeSent = true);
    } on AuthException catch (error) {
      _showMessage(error.message);
    } on Exception catch (error) {
      _showMessage('Could not send email verification code: $error');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _verifyCode() async {
    final email = _emailAddress();
    if (email == null || _codeController.text.trim().isEmpty) {
      _showMessage('Enter your email address and verification code.');
      return;
    }

    setState(() => _working = true);
    try {
      await Supabase.instance.client.auth.verifyOTP(
        type: OtpType.email,
        email: email,
        token: _codeController.text.trim(),
      );
    } on AuthException catch (error) {
      _showMessage(error.message);
    } on Exception catch (error) {
      _showMessage('Could not verify the code: $error');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Sign in')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ListView(
              padding: const EdgeInsets.all(24),
              shrinkWrap: true,
              children: [
                const Icon(Icons.directions_bus,
                    size: 52, color: Color(0xFF176B52)),
                const SizedBox(height: 16),
                const Text(
                  'Sign in with email',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text(
                  'We’ll send a one-time code to your email to protect your bookings.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _emailController,
                  enabled: !_codeSent && !_working,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(
                    labelText: 'Email address',
                    hintText: _primaryEmail,
                  ),
                ),
                if (_codeSent) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Check ${_emailController.text.trim()} for your verification code.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _codeController,
                    enabled: !_working,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Email verification code',
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _working
                      ? null
                      : _codeSent
                          ? _verifyCode
                          : _sendCode,
                  child: _working
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          _codeSent ? 'Verify code' : 'Send verification code'),
                ),
                if (_codeSent)
                  TextButton(
                    onPressed: _working
                        ? null
                        : () => setState(() {
                              _codeSent = false;
                              _codeController.clear();
                            }),
                    child: const Text('Use a different email address'),
                  ),
              ],
            ),
          ),
        ),
      );
}
