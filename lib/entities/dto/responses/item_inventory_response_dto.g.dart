// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_inventory_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ItemInventoryResponseDtoImpl _$$ItemInventoryResponseDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$ItemInventoryResponseDtoImpl(
      stt: (json['stt'] as num?)?.toInt(),
      khuVuc: json['khuVuc'] as String?,
      quay: json['quay'] as String?,
      ke: json['ke'] as String?,
      maSp: json['maSp'] as String?,
      tenSp: json['tenSp'] as String?,
      barcode: json['barcode'] as String?,
      soLuong: (json['soLuong'] as num?)?.toInt(),
      gia: (json['gia'] as num?)?.toDouble(),
      thoiGianKiem: json['thoiGianKiem'] == null
          ? null
          : DateTime.parse(json['thoiGianKiem'] as String),
      maNv: json['maNv'] as String?,
      tenNv: json['tenNv'] as String?,
      inList: json['inList'] as String?,
    );

Map<String, dynamic> _$$ItemInventoryResponseDtoImplToJson(
        _$ItemInventoryResponseDtoImpl instance) =>
    <String, dynamic>{
      'stt': instance.stt,
      'khuVuc': instance.khuVuc,
      'quay': instance.quay,
      'ke': instance.ke,
      'maSp': instance.maSp,
      'tenSp': instance.tenSp,
      'barcode': instance.barcode,
      'soLuong': instance.soLuong,
      'gia': instance.gia,
      'thoiGianKiem': instance.thoiGianKiem?.toIso8601String(),
      'maNv': instance.maNv,
      'tenNv': instance.tenNv,
      'inList': instance.inList,
    };
