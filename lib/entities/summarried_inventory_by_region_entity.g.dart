// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'summarried_inventory_by_region_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SummarriedInventoryByRegionEntityImpl
    _$$SummarriedInventoryByRegionEntityImplFromJson(
            Map<String, dynamic> json) =>
        _$SummarriedInventoryByRegionEntityImpl(
          storeId: json['storeId'] as String?,
          storeName: json['storeName'] as String?,
          inList: json['inList'] as String?,
          itemId: json['itemId'] as String?,
          itemName: json['itemName'] as String?,
          region: json['region'] as String?,
          checkTime: json['checkTime'] == null
              ? null
              : DateTime.parse(json['checkTime'] as String),
          total: (json['total'] as num?)?.toInt(),
        );

Map<String, dynamic> _$$SummarriedInventoryByRegionEntityImplToJson(
        _$SummarriedInventoryByRegionEntityImpl instance) =>
    <String, dynamic>{
      'storeId': instance.storeId,
      'storeName': instance.storeName,
      'inList': instance.inList,
      'itemId': instance.itemId,
      'itemName': instance.itemName,
      'region': instance.region,
      'checkTime': instance.checkTime?.toIso8601String(),
      'total': instance.total,
    };
