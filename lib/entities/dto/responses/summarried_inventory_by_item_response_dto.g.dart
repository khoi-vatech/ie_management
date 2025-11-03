// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'summarried_inventory_by_item_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SummarriedInventoryByItemResponseDtoImpl
    _$$SummarriedInventoryByItemResponseDtoImplFromJson(
            Map<String, dynamic> json) =>
        _$SummarriedInventoryByItemResponseDtoImpl(
          maCh: json['maCh'] as String?,
          tenCh: json['tenCh'] as String?,
          inList: json['inList'] as String?,
          maSp: json['maSp'] as String?,
          tenSp: json['tenSp'] as String?,
          thoiGianKiem: json['thoiGianKiem'] == null
              ? null
              : DateTime.parse(json['thoiGianKiem'] as String),
          tongSoLuong: (json['tongSoLuong'] as num?)?.toInt(),
        );

Map<String, dynamic> _$$SummarriedInventoryByItemResponseDtoImplToJson(
        _$SummarriedInventoryByItemResponseDtoImpl instance) =>
    <String, dynamic>{
      'maCh': instance.maCh,
      'tenCh': instance.tenCh,
      'inList': instance.inList,
      'maSp': instance.maSp,
      'tenSp': instance.tenSp,
      'thoiGianKiem': instance.thoiGianKiem?.toIso8601String(),
      'tongSoLuong': instance.tongSoLuong,
    };
