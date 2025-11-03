import 'package:freezed_annotation/freezed_annotation.dart';

part 'sampling_item_request_dto.freezed.dart';
part 'sampling_item_request_dto.g.dart';

@freezed
class SamplingItemRequestDto with _$SamplingItemRequestDto {
  const factory SamplingItemRequestDto({
    String? maKk,
    String? maSp,
    int? soLuong,
    String? khuvuc,
    String? quay,
    String? ke,
    @Default('') String maNv,
    @Default('') String tenNv,
  }) = _SamplingItemRequestDto;

  factory SamplingItemRequestDto.fromJson(Map<String, dynamic> json) =>
      _$SamplingItemRequestDtoFromJson(json);
}
