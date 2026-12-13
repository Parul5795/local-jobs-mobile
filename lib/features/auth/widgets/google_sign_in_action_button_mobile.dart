import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/google_sign_in_service.dart';

class GoogleSignInActionButton extends ConsumerStatefulWidget {
  final Future<void> Function(String idToken) onIdToken;

  const GoogleSignInActionButton({super.key, required this.onIdToken});

  @override
  ConsumerState<GoogleSignInActionButton> createState() =>
      _GoogleSignInActionButtonState();
}

class _GoogleSignInActionButtonState
    extends ConsumerState<GoogleSignInActionButton> {
  bool _loading = false;

  Future<void> _signIn() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final idToken = await ref
          .read(googleSignInServiceProvider)
          .authenticate();
      if (idToken != null && mounted) await widget.onIdToken(idToken);
    } on GoogleAuthenticationException catch (error) {
      if (mounted) _showError(error.message);
    } catch (_) {
      if (mounted) _showError('Google sign-in could not be completed.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: _loading ? null : _signIn,
    icon: _loading
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.g_mobiledata, size: 24),
    label: const Text('Continue with Google'),
  );
}
