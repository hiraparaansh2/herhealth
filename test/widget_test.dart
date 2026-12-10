import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:herhealth/services/api_error.dart';

DioException _error({int? status, Object? data, DioExceptionType type = DioExceptionType.badResponse}) {
  final options = RequestOptions(path: '/api/test');
  return DioException(
    requestOptions: options,
    type: type,
    response: status == null ? null : Response(requestOptions: options, statusCode: status, data: data),
  );
}

void main() {
  test('backend error body is shown to the user', () {
    expect(apiErrorMessage(_error(status: 409, data: {'error': 'Slot already booked'})), 'Slot already booked');
  });

  test('validation field errors are included', () {
    final e = _error(status: 400, data: {
      'error': 'Validation failed',
      'fields': {'description': 'must be 10 to 2000 characters'},
    });
    expect(apiErrorMessage(e), 'Validation failed: must be 10 to 2000 characters');
  });

  test('network and server failures get friendly messages', () {
    expect(apiErrorMessage(_error(type: DioExceptionType.connectionError)), contains('Cannot reach the server'));
    expect(apiErrorMessage(_error(status: 500)), contains('Server error'));
    expect(apiErrorStatus(_error(status: 403)), 403);
    expect(apiErrorStatus(Exception('x')), isNull);
  });
}
