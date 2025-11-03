// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$BaseResponseDtoImpl _$$BaseResponseDtoImplFromJson(
        Map<String, dynamic> json) =>
    _$BaseResponseDtoImpl(
      code: (json['code'] as num?)?.toInt() ?? 500,
      message: json['message'] as String? ?? '',
      data: readData(json, 'data'),
    );

Map<String, dynamic> _$$BaseResponseDtoImplToJson(
        _$BaseResponseDtoImpl instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'data': instance.data,
    };
