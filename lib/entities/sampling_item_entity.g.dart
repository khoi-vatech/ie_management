// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sampling_item_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SamplingItemEntityImpl _$$SamplingItemEntityImplFromJson(
        Map<String, dynamic> json) =>
    _$SamplingItemEntityImpl(
      id: json['id'] as String?,
      name: json['name'] as String?,
      barcode: json['barcode'] as String?,
      quantity: (json['quantity'] as num?)?.toInt(),
      samplingQuantity: (json['samplingQuantity'] as num?)?.toInt(),
      price: (json['price'] as num?)?.toDouble(),
      region: json['region'] as String?,
      shelf: json['shelf'] as String?,
      rack: json['rack'] as String?,
      isLocallyAdded: json['isLocallyAdded'] as bool? ?? true,
    );

Map<String, dynamic> _$$SamplingItemEntityImplToJson(
        _$SamplingItemEntityImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'barcode': instance.barcode,
      'quantity': instance.quantity,
      'samplingQuantity': instance.samplingQuantity,
      'price': instance.price,
      'region': instance.region,
      'shelf': instance.shelf,
      'rack': instance.rack,
      'isLocallyAdded': instance.isLocallyAdded,
    };
