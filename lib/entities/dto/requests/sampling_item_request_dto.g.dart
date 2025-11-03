// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sampling_item_request_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SamplingItemRequestDtoImpl _$$SamplingItemRequestDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$SamplingItemRequestDtoImpl(
      maKk: json['maKk'] as String?,
      maSp: json['maSp'] as String?,
      soLuong: (json['soLuong'] as num?)?.toInt(),
      khuvuc: json['khuvuc'] as String?,
      quay: json['quay'] as String?,
      ke: json['ke'] as String?,
      maNv: json['maNv'] as String? ?? '',
      tenNv: json['tenNv'] as String? ?? '',
    );

Map<String, dynamic> _$$SamplingItemRequestDtoImplToJson(
        _$SamplingItemRequestDtoImpl instance) =>
    <String, dynamic>{
      'maKk': instance.maKk,
      'maSp': instance.maSp,
      'soLuong': instance.soLuong,
      'khuvuc': instance.khuvuc,
      'quay': instance.quay,
      'ke': instance.ke,
      'maNv': instance.maNv,
      'tenNv': instance.tenNv,
    };
