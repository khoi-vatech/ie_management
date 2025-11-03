import 'package:freezed_annotation/freezed_annotation.dart';

part 'item_inventory_response_dto.freezed.dart';
part 'item_inventory_response_dto.g.dart';

@freezed
class ItemInventoryResponseDto with _$ItemInventoryResponseDto {
  const factory ItemInventoryResponseDto({
    int? stt,
    String? khuVuc,
    String? quay,
    String? ke,
    String? maSp,
    String? tenSp,
    String? barcode,
    int? soLuong,
    double? gia,
    DateTime? thoiGianKiem,
    String? maNv,
    String? tenNv,
    String? inList,
  }) = _ItemInventoryResponseDto;

  factory ItemInventoryResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ItemInventoryResponseDtoFromJson(json);
}
