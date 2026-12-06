import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_jobs_mobile/features/localjobs/data/localjobs_api_service.dart';

void main() {
  test('job and ad contact actions send listing ID and method', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5064'));
    final requests = <RequestOptions>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: 200,
              data: {'contactMobileNumber': '+919876543210'},
            ),
          );
        },
      ),
    );
    final service = LocalJobsApiService(dio);

    final jobResult = await service.contactJob('job-42', 'Call');
    final adResult = await service.contactAd('ad-17', 'WhatsApp');

    expect(requests.map((request) => '${request.method} ${request.path}'), [
      'POST /api/jobs/job-42/contact-action',
      'POST /api/ads/ad-17/contact-action',
    ]);
    expect(requests[0].data, {'method': 'Call'});
    expect(requests[1].data, {'method': 'WhatsApp'});
    expect(jobResult.contactMobileNumber, '+919876543210');
    expect(adResult.contactMobileNumber, '+919876543210');
  });
}
