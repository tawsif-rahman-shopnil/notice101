import 'package:dio/dio.dart';

import 'dto/notice_dto.dart';

/// Thin, typed wrapper around the notices endpoints.
class NoticesApi {
  const NoticesApi(this._dio);

  final Dio _dio;

  Future<NoticesResponseDto> getNotices({bool unreadOnly = false}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unreadOnly ? const {'filter': 'unread'} : null,
    );
    return NoticesResponseDto.fromJson(response.data!);
  }

  Future<ReadStateResponseDto> setRead(
    String id, {
    required bool isRead,
  }) async {
    final action = isRead ? 'read' : 'unread';
    final response = await _dio.post<Map<String, dynamic>>(
      '/notices/${Uri.encodeComponent(id)}/$action',
    );
    return ReadStateResponseDto.fromJson(response.data!);
  }

  Future<ReadAllResponseDto> markAllRead() async {
    final response = await _dio.post<Map<String, dynamic>>('/notices/read-all');
    return ReadAllResponseDto.fromJson(response.data!);
  }
}
