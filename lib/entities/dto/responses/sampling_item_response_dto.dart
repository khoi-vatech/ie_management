import 'package:freezed_annotation/freezed_annotation.dart';

part 'sampling_item_response_dto.freezed.dart';
part 'sampling_item_response_dto.g.dart';

@freezed
class SamplingItemResponseDto with _$SamplingItemResponseDto {
  const factory SamplingItemResponseDto({
    String? maSp,
    String? tenSp,
    String? barcode,
    int? slgKiemKe,
    int? slgSampling,
    int? slgChenhLech,
    double? gia,
    String? khuVuc,
    String? quay,
    String? ke,
  }) = _SamplingItemResponseDto;

  factory SamplingItemResponseDto.fromJson(Map<String, dynamic> json) =>
      _$SamplingItemResponseDtoFromJson(json);
}
