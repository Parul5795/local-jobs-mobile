import 'package:flutter_test/flutter_test.dart';
import 'package:local_jobs_mobile/features/auth/data/google_sign_in_service.dart';

void main() {
  const webClientId = 'web-client.apps.googleusercontent.com';

  test('Web initialization uses clientId, not serverClientId', () {
    final options = googleSignInOptions(isWeb: true, webClientId: webClientId);

    expect(options.clientId, webClientId);
    expect(options.serverClientId, isNull);
  });

  test('Android initialization uses the Web ID as serverClientId', () {
    final options = googleSignInOptions(isWeb: false, webClientId: webClientId);

    expect(options.clientId, isNull);
    expect(options.serverClientId, webClientId);
  });
}
