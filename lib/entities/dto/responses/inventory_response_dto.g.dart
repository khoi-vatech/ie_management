// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$InventoryResponseDtoImpl _$$InventoryResponseDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$InventoryResponseDtoImpl(
      maKk: json['maKk'] as String?,
      ngayKk: json['ngayKk'] as String?,
      maCh: json['maCh'] as String?,
      tenCh: json['tenCh'] as String?,
      samplingKhuVuc: json['samplingKhuVuc'] as bool? ?? false,
      samplingSanPham: json['samplingSanPham'] as bool? ?? false,
      ghiChu: json['ghiChu'] as String?,
      danhSach: (json['danhSach'] as List<dynamic>?)
          ?.map((e) =>
              ItemInventoryResponseDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$InventoryResponseDtoImplToJson(
        _$InventoryResponseDtoImpl instance) =>
    <String, dynamic>{
      'maKk': instance.maKk,
      'ngayKk': instance.ngayKk,
      'maCh': instance.maCh,
      'tenCh': instance.tenCh,
      'samplingKhuVuc': instance.samplingKhuVuc,
      'samplingSanPham': instance.samplingSanPham,
      'ghiChu': instance.ghiChu,
      'danhSach': instance.danhSach,
    };
