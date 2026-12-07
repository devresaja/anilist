import 'package:anilist/core/env/env.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isRateLimited => statusCode == 429;
  bool get isNotFound => statusCode == 404;

  @override
  String toString() => message;
}

/// Keeps TenraiApi testable without pulling Dio into the signature.
abstract class ApiClientLike {
  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query});
}

/// Thin wrapper around Dio for the Tenrai catalogue API.
///
/// Retries once on 429 using the `Retry-After` header, which the API reports
/// when the public rate limit (4 rps / 120 rpm per IP) is exceeded.
class ApiClient implements ApiClientLike {
  ApiClient({Dio? dio, String? baseUrl})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl ?? Env.apiBaseUrl,
                connectTimeout: const Duration(seconds: 12),
                receiveTimeout: const Duration(seconds: 20),
                headers: const {'Accept': 'application/json'},
              ),
            );

  final Dio _dio;

  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
    bool retryOnRateLimit = true,
  }) async {
    try {
      final response = await _dio.get<dynamic>(path, queryParameters: query);
      final data = response.data;
      if (data is Map<String, dynamic>) return data;
      throw ApiException('Unexpected response shape from $path');
    } on DioException catch (e) {
      debugPrint(
        '[api] ${e.type.name} ${e.requestOptions.uri} status=${e.response?.statusCode} msg=${e.message}',
      );
      if (e.response?.statusCode == 429 && retryOnRateLimit) {
        final wait = _retryAfter(e.response) ?? const Duration(seconds: 2);
        await Future<void>.delayed(wait);
        return get(path, query: query, retryOnRateLimit: false);
      }
      throw _mapError(e);
    }
  }

  Duration? _retryAfter(Response<dynamic>? response) {
    final raw = response?.headers.value('retry-after');
    final seconds = int.tryParse(raw ?? '');
    if (seconds == null) return null;
    return Duration(seconds: seconds.clamp(1, 5));
  }

  ApiException _mapError(DioException e) {
    final status = e.response?.statusCode;
    final payload = e.response?.data;
    if (payload is Map && payload['message'] is String) {
      return ApiException(payload['message'] as String, statusCode: status);
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return ApiException(
          'Koneksi ke katalog terlalu lama. Coba lagi.',
          statusCode: status,
        );
      case DioExceptionType.connectionError:
        return ApiException(
          'Tidak bisa menghubungi katalog. Cek koneksi kamu.',
          statusCode: status,
        );
      default:
        break;
    }
    if (status == 429) {
      return ApiException(
        'Terlalu banyak permintaan. Tunggu sebentar lalu coba lagi.',
        statusCode: 429,
      );
    }
    if (status == 404) {
      return ApiException('Judul ini tidak ada di katalog.', statusCode: 404);
    }
    return ApiException(
      'Gagal memuat data${status != null ? ' ($status)' : ''}.',
      statusCode: status,
    );
  }
}
