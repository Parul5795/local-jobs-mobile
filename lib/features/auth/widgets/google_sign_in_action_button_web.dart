import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in_web/web_only.dart' as google_web;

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
  StreamSubscription<String>? _subscription;
  Object? _initializationError;
  bool _initializing = true;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final service = ref.read(googleSignInServiceProvider);
    try {
      await service.initialize();
      _subscription = service.idTokens.listen(
        (token) => widget.onIdToken(token),
        onError: (_) => _showError(
          'Google sign-in could not be completed. Please try again.',
        ),
      );
    } catch (error) {
      _initializationError = error;
    } finally {
      if (mounted) setState(() => _initializing = false);
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_initializing) {
      return const Center(
        child: SizedBox.square(
          dimension: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    if (_initializationError != null) {
      return const Text('Google sign-in is not available in this build.');
    }
    return Center(child: google_web.renderButton());
  }
}
