import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/constants/api_constants.dart';

final googleSignInServiceProvider = Provider<GoogleSignInService>(
  (ref) => GoogleSignInService(),
);

class GoogleSignInService {
  final GoogleSignIn _googleSignIn;
  Future<void>? _initialization;

  GoogleSignInService({GoogleSignIn? googleSignIn})
    : _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  Future<void> initialize() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    final webClientId = ApiConstants.googleWebClientId.trim();
    if (webClientId.isEmpty) {
      throw const GoogleAuthenticationException(
        'Google sign-in is not configured for this build.',
      );
    }
    final options = googleSignInOptions(
      isWeb: kIsWeb,
      webClientId: webClientId,
    );
    await _googleSignIn.initialize(
      clientId: options.clientId,
      serverClientId: options.serverClientId,
    );
  }

  Future<String?> authenticate() async {
    await initialize();
    if (!_googleSignIn.supportsAuthenticate()) {
      throw const GoogleAuthenticationException(
        'Use the Google sign-in button to continue.',
      );
    }
    try {
      final account = await _googleSignIn.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const GoogleAuthenticationException(
          'Google did not return an ID token. Please try again.',
        );
      }
      return idToken;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      throw const GoogleAuthenticationException(
        'Google sign-in could not be completed. Check your configuration and try again.',
      );
    }
  }

  Stream<String> get idTokens => _googleSignIn.authenticationEvents
      .where((event) => event is GoogleSignInAuthenticationEventSignIn)
      .map(
        (event) => (event as GoogleSignInAuthenticationEventSignIn)
            .user
            .authentication
            .idToken,
      )
      .where((token) => token != null && token.isNotEmpty)
      .cast<String>();
}

@visibleForTesting
({String? clientId, String? serverClientId}) googleSignInOptions({
  required bool isWeb,
  required String webClientId,
}) => (
  clientId: isWeb ? webClientId : null,
  serverClientId: isWeb ? null : webClientId,
);

class GoogleAuthenticationException implements Exception {
  final String message;

  const GoogleAuthenticationException(this.message);
}
