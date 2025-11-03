import 'package:freezed_annotation/freezed_annotation.dart';

part 'store_response_dto.freezed.dart';
part 'store_response_dto.g.dart';

@freezed
class StoreResponseDto with _$StoreResponseDto {
  const factory StoreResponseDto({
    String? maCh,
    String? tenCh,
    String? loai,
    String? sdt,
    String? diaChi,
    String? nguoiDaiDien,
    String? nguoiTao,
    String? ngayTao,
    String? nguoiCapNhat,
    String? ngayCapNhat,

  }) = _StoreResponseDto;

  factory StoreResponseDto.fromJson(Map<String, dynamic> json) =>
      _$StoreResponseDtoFromJson(json);
}
