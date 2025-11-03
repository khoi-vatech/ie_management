import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../entities/dto/responses/item_inventory_response_dto.dart';

part 'inventory_response_dto.freezed.dart';
part 'inventory_response_dto.g.dart';

@freezed
class InventoryResponseDto with _$InventoryResponseDto {
  const factory InventoryResponseDto({
    String? maKk,
    String? ngayKk,
    String? maCh,
    String? tenCh,
    @Default(false) bool samplingKhuVuc,
    @Default(false) bool samplingSanPham,
    String? ghiChu,
    List<ItemInventoryResponseDto>? danhSach,
  }) = _InventoryResponseDto;

  factory InventoryResponseDto.fromJson(Map<String, dynamic> json) =>
      _$InventoryResponseDtoFromJson(json);
}
