import 'package:freezed_annotation/freezed_annotation.dart';

part 'summarried_inventory_by_item_response_dto.freezed.dart';
part 'summarried_inventory_by_item_response_dto.g.dart';

@freezed
class SummarriedInventoryByItemResponseDto
    with _$SummarriedInventoryByItemResponseDto {
  const factory SummarriedInventoryByItemResponseDto({
    String? maCh,
    String? tenCh,
    String? inList,
    String? maSp,
    String? tenSp,
    DateTime? thoiGianKiem,
    int? tongSoLuong,
  }) = _SummarriedInventoryByItemResponseDto;

  factory SummarriedInventoryByItemResponseDto.fromJson(
    Map<String, dynamic> json,
  ) => _$SummarriedInventoryByItemResponseDtoFromJson(json);
}
