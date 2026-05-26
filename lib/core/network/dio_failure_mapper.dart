import 'package:dio/dio.dart';

import '../error/failures.dart';

Failure failureFromDio(DioException error) {
  if (error.response?.statusCode == 429) {
    return const RateLimitFailure();
  }
  return ServerFailure(message: error.message ?? 'Server error');
}
