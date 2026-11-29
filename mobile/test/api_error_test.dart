import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:farmer_connect/core/api/api_error.dart';

void main() {
  test('parses a non-empty account suspension reason', () {
    final request = RequestOptions(path: '/api/auth/otp/request');
    final error = DioException(
      requestOptions: request,
      response: Response<Map<String, dynamic>>(
        requestOptions: request,
        statusCode: 403,
        data: const {
          'code': 'ACCOUNT_SUSPENDED',
          'message': 'Account suspended',
          'reason': 'Please contact support.',
        },
      ),
    );

    final parsed = ApiError.fromDioException(error);

    expect(parsed.code, 'ACCOUNT_SUSPENDED');
    expect(parsed.reason, 'Please contact support.');
  });

  test('ignores a blank suspension reason', () {
    final request = RequestOptions(path: '/api/auth/otp/request');
    final error = DioException(
      requestOptions: request,
      response: Response<Map<String, dynamic>>(
        requestOptions: request,
        statusCode: 403,
        data: const {
          'code': 'ACCOUNT_SUSPENDED',
          'message': 'Account suspended',
          'reason': '   ',
        },
      ),
    );

    expect(ApiError.fromDioException(error).reason, isNull);
  });
}
