// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sampling_item_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SamplingItemResponseDtoImpl _$$SamplingItemResponseDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$SamplingItemResponseDtoImpl(
      maSp: json['maSp'] as String?,
      tenSp: json['tenSp'] as String?,
      barcode: json['barcode'] as String?,
      slgKiemKe: (json['slgKiemKe'] as num?)?.toInt(),
      slgSampling: (json['slgSampling'] as num?)?.toInt(),
      slgChenhLech: (json['slgChenhLech'] as num?)?.toInt(),
      gia: (json['gia'] as num?)?.toDouble(),
      khuVuc: json['khuVuc'] as String?,
      quay: json['quay'] as String?,
      ke: json['ke'] as String?,
    );

Map<String, dynamic> _$$SamplingItemResponseDtoImplToJson(
        _$SamplingItemResponseDtoImpl instance) =>
    <String, dynamic>{
      'maSp': instance.maSp,
      'tenSp': instance.tenSp,
      'barcode': instance.barcode,
      'slgKiemKe': instance.slgKiemKe,
      'slgSampling': instance.slgSampling,
      'slgChenhLech': instance.slgChenhLech,
      'gia': instance.gia,
      'khuVuc': instance.khuVuc,
      'quay': instance.quay,
      'ke': instance.ke,
    };
