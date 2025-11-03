// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_inventory_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ItemInventoryEntityImpl _$$ItemInventoryEntityImplFromJson(
        Map<String, dynamic> json) =>
    _$ItemInventoryEntityImpl(
      no: (json['no'] as num?)?.toInt(),
      regionName: json['regionName'] as String?,
      shelf: json['shelf'] as String?,
      rack: json['rack'] as String?,
      itemId: json['itemId'] as String?,
      itemName: json['itemName'] as String?,
      barcode: json['barcode'] as String?,
      quantity: (json['quantity'] as num?)?.toInt(),
      price: (json['price'] as num?)?.toDouble(),
      inList: json['inList'] as String?,
      checkTime: json['checkTime'] == null
          ? null
          : DateTime.parse(json['checkTime'] as String),
      staffId: json['staffId'] as String?,
      staffName: json['staffName'] as String?,
    );

Map<String, dynamic> _$$ItemInventoryEntityImplToJson(
        _$ItemInventoryEntityImpl instance) =>
    <String, dynamic>{
      'no': instance.no,
      'regionName': instance.regionName,
      'shelf': instance.shelf,
      'rack': instance.rack,
      'itemId': instance.itemId,
      'itemName': instance.itemName,
      'barcode': instance.barcode,
      'quantity': instance.quantity,
      'price': instance.price,
      'inList': instance.inList,
      'checkTime': instance.checkTime?.toIso8601String(),
      'staffId': instance.staffId,
      'staffName': instance.staffName,
    };
