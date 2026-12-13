import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_jobs_mobile/core/network/api_client.dart';
import 'package:local_jobs_mobile/core/storage/secure_storage_service.dart';
import 'package:local_jobs_mobile/features/auth/data/auth_api_service.dart';
import 'package:local_jobs_mobile/features/auth/models/google_auth_request.dart';

void main() {
  test(
    'new Google identity receives account type selection challenge',
    () async {
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5064'));
      RequestOptions? capturedRequest;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedRequest = options;
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: 202,
                data: {'requiresAccountTypeSelection': true},
              ),
            );
          },
        ),
      );
      final service = AuthApiServiceImpl(
        ApiClient(_EmptySecureStorage(), dio: dio),
      );

      final response = await service.googleSignIn(
        const GoogleAuthRequest(idToken: 'google-id-token'),
      );

      expect(capturedRequest?.method, 'POST');
      expect(capturedRequest?.path, '/api/auth/google');
      expect(capturedRequest?.data, {'idToken': 'google-id-token'});
      expect(capturedRequest?.headers.containsKey('Authorization'), isFalse);
      expect(response, isNull);
    },
  );

  test(
    'returning Google identity uses backend account type without selection',
    () async {
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5064'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: 200,
              data: {
                'token': 'localjobs-jwt',
                'userId': 'employer-7',
                'name': 'Local Employer',
                'email': 'employer@example.test',
                'accountType': 'Employer',
              },
            ),
          ),
        ),
      );
      final service = AuthApiServiceImpl(
        ApiClient(_EmptySecureStorage(), dio: dio),
      );

      final response = await service.googleSignIn(
        const GoogleAuthRequest(idToken: 'google-id-token'),
      );

      expect(response?.user.role, 'Employer');
    },
  );
}

class _EmptySecureStorage extends SecureStorageService {
  @override
  Future<String?> getAccessToken() async => null;
}
