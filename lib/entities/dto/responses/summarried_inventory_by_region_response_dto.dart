import 'package:freezed_annotation/freezed_annotation.dart';

part 'summarried_inventory_by_region_response_dto.freezed.dart';
part 'summarried_inventory_by_region_response_dto.g.dart';

@freezed
class SummarriedInventoryByRegionResponseDto
    with _$SummarriedInventoryByRegionResponseDto {
  const factory SummarriedInventoryByRegionResponseDto({
    String? maCh,
    String? tenCh,
    String? inList,
    String? maSp,
    String? tenSp,
    String? khuVuc,
    DateTime? thoiGianKiem,
    int? tongSoLuong,
  }) = _SummarriedInventoryByRegionResponseDto;

  factory SummarriedInventoryByRegionResponseDto.fromJson(
    Map<String, dynamic> json,
  ) => _$SummarriedInventoryByRegionResponseDtoFromJson(json);
}
