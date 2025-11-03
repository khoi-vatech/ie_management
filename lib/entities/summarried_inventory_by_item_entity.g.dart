// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'summarried_inventory_by_item_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SummarriedInventoryByItemEntityImpl
    _$$SummarriedInventoryByItemEntityImplFromJson(Map<String, dynamic> json) =>
        _$SummarriedInventoryByItemEntityImpl(
          storeId: json['storeId'] as String?,
          storeName: json['storeName'] as String?,
          inList: json['inList'] as String?,
          itemId: json['itemId'] as String?,
          itemName: json['itemName'] as String?,
          checkTime: json['checkTime'] == null
              ? null
              : DateTime.parse(json['checkTime'] as String),
          total: (json['total'] as num?)?.toInt(),
        );

Map<String, dynamic> _$$SummarriedInventoryByItemEntityImplToJson(
        _$SummarriedInventoryByItemEntityImpl instance) =>
    <String, dynamic>{
      'storeId': instance.storeId,
      'storeName': instance.storeName,
      'inList': instance.inList,
      'itemId': instance.itemId,
      'itemName': instance.itemName,
      'checkTime': instance.checkTime?.toIso8601String(),
      'total': instance.total,
    };
