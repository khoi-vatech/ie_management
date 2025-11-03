// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'summarried_inventory_by_region_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SummarriedInventoryByRegionResponseDtoImpl
    _$$SummarriedInventoryByRegionResponseDtoImplFromJson(
            Map<String, dynamic> json) =>
        _$SummarriedInventoryByRegionResponseDtoImpl(
          maCh: json['maCh'] as String?,
          tenCh: json['tenCh'] as String?,
          inList: json['inList'] as String?,
          maSp: json['maSp'] as String?,
          tenSp: json['tenSp'] as String?,
          khuVuc: json['khuVuc'] as String?,
          thoiGianKiem: json['thoiGianKiem'] == null
              ? null
              : DateTime.parse(json['thoiGianKiem'] as String),
          tongSoLuong: (json['tongSoLuong'] as num?)?.toInt(),
        );

Map<String, dynamic> _$$SummarriedInventoryByRegionResponseDtoImplToJson(
        _$SummarriedInventoryByRegionResponseDtoImpl instance) =>
    <String, dynamic>{
      'maCh': instance.maCh,
      'tenCh': instance.tenCh,
      'inList': instance.inList,
      'maSp': instance.maSp,
      'tenSp': instance.tenSp,
      'khuVuc': instance.khuVuc,
      'thoiGianKiem': instance.thoiGianKiem?.toIso8601String(),
      'tongSoLuong': instance.tongSoLuong,
    };
