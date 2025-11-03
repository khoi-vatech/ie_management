// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'store_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$StoreEntityImpl _$$StoreEntityImplFromJson(Map<String, dynamic> json) =>
    _$StoreEntityImpl(
      id: json['id'] as String?,
      name: json['name'] as String?,
      type: json['type'] as String?,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      representative: json['representative'] as String?,
      creator: json['creator'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedBy: json['updatedBy'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );

Map<String, dynamic> _$$StoreEntityImplToJson(_$StoreEntityImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': instance.type,
      'phone': instance.phone,
      'address': instance.address,
      'representative': instance.representative,
      'creator': instance.creator,
      'createdAt': instance.createdAt,
      'updatedBy': instance.updatedBy,
      'updatedAt': instance.updatedAt,
    };
