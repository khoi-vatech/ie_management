import 'package:freezed_annotation/freezed_annotation.dart';

part 'base_response_dto.freezed.dart';
part 'base_response_dto.g.dart';

@freezed
class BaseResponseDto with _$BaseResponseDto {
  const factory BaseResponseDto({
    @Default(500) int code,
    @Default('') String message,
    @JsonKey(name: 'data', readValue: readData) dynamic data,
  }) = _BaseResponseDto;

  factory BaseResponseDto.fromJson(Map<String, dynamic> json) =>
      _$BaseResponseDtoFromJson(json);
}

Object? readData(Map json, String key) {
  return json['data'] ?? json['token'] ?? json['errorMessage'];
}
