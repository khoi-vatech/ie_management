// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$InventoryEntityImpl _$$InventoryEntityImplFromJson(
        Map<String, dynamic> json) =>
    _$InventoryEntityImpl(
      id: json['id'] as String?,
      date: json['date'] as String?,
      storeId: json['storeId'] as String?,
      storeName: json['storeName'] as String?,
      note: json['note'] as String?,
      samplingRegion: json['samplingRegion'] as bool?,
      samplingItems: json['samplingItems'] as bool?,
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => ItemInventoryEntity.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$InventoryEntityImplToJson(
        _$InventoryEntityImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'date': instance.date,
      'storeId': instance.storeId,
      'storeName': instance.storeName,
      'note': instance.note,
      'samplingRegion': instance.samplingRegion,
      'samplingItems': instance.samplingItems,
      'items': instance.items,
    };
