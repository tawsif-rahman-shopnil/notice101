import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/notice.dart';

part 'notice_dto.freezed.dart';
part 'notice_dto.g.dart';

/// A notice exactly as the API sends it (snake_case keys, see build.yaml).
@freezed
abstract class NoticeDto with _$NoticeDto {
  const NoticeDto._();

  const factory NoticeDto({
    required String id,
    required String category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,
    String? link,
  }) = _NoticeDto;

  factory NoticeDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeDtoFromJson(json);

  Notice toDomain() => Notice(
    id: id,
    category: NoticeCategory.parse(category),
    title: LocalizedText(en: titleEn, bn: titleBn),
    body: LocalizedText(en: bodyEn, bn: bodyBn),
    publishedAt: publishedAt,
    isRead: isRead,
    attachment: link == null ? null : Uri.tryParse(link!),
  );
}

/// `GET /notices` → `{ server_time, notices: [...] }`
@freezed
abstract class NoticesResponseDto with _$NoticesResponseDto {
  const factory NoticesResponseDto({
    required DateTime serverTime,
    required List<NoticeDto> notices,
  }) = _NoticesResponseDto;

  factory NoticesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$NoticesResponseDtoFromJson(json);
}

/// `POST /notices/{id}/read` → `{ id, is_read }`
@freezed
abstract class ReadStateResponseDto with _$ReadStateResponseDto {
  const factory ReadStateResponseDto({
    required String id,
    required bool isRead,
  }) = _ReadStateResponseDto;

  factory ReadStateResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ReadStateResponseDtoFromJson(json);
}

/// `POST /notices/read-all` → `{ updated }`
@freezed
abstract class ReadAllResponseDto with _$ReadAllResponseDto {
  const factory ReadAllResponseDto({required int updated}) =
      _ReadAllResponseDto;

  factory ReadAllResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ReadAllResponseDtoFromJson(json);
}
