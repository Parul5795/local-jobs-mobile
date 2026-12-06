import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_jobs_mobile/features/localjobs/data/localjobs_api_service.dart';
import 'package:local_jobs_mobile/features/localjobs/models/localjobs_requests.dart';

void main() {
  test('create ad posts to the backend new-ad endpoint', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5064'));
    RequestOptions? capturedRequest;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          capturedRequest = options;
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: 200,
              data: {
                'id': 'ad-id',
                'title': 'Local service',
                'description': 'Available nearby',
                'adCategoryId': 2,
                'adCategoryName': 'Services',
                'cityId': 1,
                'cityName': 'Pune',
                'cityState': 'Maharashtra',
                'userId': 'user-id',
                'userName': 'Local user',
                'isActive': true,
                'createdAt': '2026-10-25T00:00:00Z',
                'updatedAt': '2026-10-25T00:00:00Z',
                'contactPersonName': 'Asha',
                'contactMobileNumber': '9876543210',
                'allowPhoneCall': true,
                'allowWhatsApp': false,
              },
            ),
          );
        },
      ),
    );

    final ad = await LocalJobsApiService(dio).createAd(
      const AdWriteRequest(
        title: 'Local service',
        description: 'Available nearby',
        adCategoryId: 2,
        cityId: 1,
        contactPersonName: 'Asha',
        contactMobileNumber: '9876543210',
        allowPhoneCall: true,
      ),
    );

    expect(capturedRequest?.method, 'POST');
    expect(capturedRequest?.path, '/api/ads/new');
    expect(capturedRequest?.data['adCategoryId'], 2);
    expect(capturedRequest?.data['contactPersonName'], 'Asha');
    expect(capturedRequest?.data['contactMobileNumber'], '9876543210');
    expect(capturedRequest?.data['allowPhoneCall'], isTrue);
    expect(capturedRequest?.data['allowWhatsApp'], isFalse);
    expect(ad.contactMobileNumber, '9876543210');
    expect(ad.id, 'ad-id');
  });
  test('ad edit uses owner update endpoint and contract field names', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5064'));
    RequestOptions? capturedRequest;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          capturedRequest = options;
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: 200,
              data: {
                'id': 'ad-id',
                'title': 'Local service',
                'description': 'Available nearby',
                'adCategoryId': 2,
                'adCategoryName': 'Services',
                'cityId': 1,
                'cityName': 'Pune',
                'cityState': 'Maharashtra',
                'userId': 'user-id',
                'userName': 'Local user',
                'isActive': true,
                'createdAt': '2026-10-25T00:00:00Z',
                'updatedAt': '2026-10-25T00:00:00Z',
                'contactPersonName': 'Asha',
                'contactMobileNumber': '9876543210',
                'allowPhoneCall': true,
                'allowWhatsApp': false,
              },
            ),
          );
        },
      ),
    );

    await LocalJobsApiService(dio).updateAd(
      'ad-id',
      const AdWriteRequest(
        title: 'Local service',
        description: 'Available nearby',
        adCategoryId: 2,
        cityId: 1,
        isActive: true,
        contactPersonName: 'Asha',
        contactMobileNumber: '9876543210',
        allowPhoneCall: true,
      ),
    );

    expect(capturedRequest?.method, 'PUT');
    expect(capturedRequest?.path, '/api/ads/ad-id');
    final body = Map<String, dynamic>.from(capturedRequest!.data as Map);
    expect(body['isActive'], isTrue);
    expect(body['contactPersonName'], 'Asha');
    expect(body['contactMobileNumber'], '9876543210');
    expect(body['allowPhoneCall'], isTrue);
    expect(body['allowWhatsApp'], isFalse);
    expect(body.containsKey('userId'), isFalse);
  });
}
