// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'base_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

BaseResponseDto _$BaseResponseDtoFromJson(Map<String, dynamic> json) {
  return _BaseResponseDto.fromJson(json);
}

/// @nodoc
mixin _$BaseResponseDto {
  int get code => throw _privateConstructorUsedError;
  String get message => throw _privateConstructorUsedError;
  @JsonKey(name: 'data', readValue: readData)
  dynamic get data => throw _privateConstructorUsedError;

  /// Serializes this BaseResponseDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of BaseResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BaseResponseDtoCopyWith<BaseResponseDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BaseResponseDtoCopyWith<$Res> {
  factory $BaseResponseDtoCopyWith(
          BaseResponseDto value, $Res Function(BaseResponseDto) then) =
      _$BaseResponseDtoCopyWithImpl<$Res, BaseResponseDto>;
  @useResult
  $Res call(
      {int code,
      String message,
      @JsonKey(name: 'data', readValue: readData) dynamic data});
}

/// @nodoc
class _$BaseResponseDtoCopyWithImpl<$Res, $Val extends BaseResponseDto>
    implements $BaseResponseDtoCopyWith<$Res> {
  _$BaseResponseDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BaseResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? code = null,
    Object? message = null,
    Object? data = freezed,
  }) {
    return _then(_value.copyWith(
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as int,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      data: freezed == data
          ? _value.data
          : data // ignore: cast_nullable_to_non_nullable
              as dynamic,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$BaseResponseDtoImplCopyWith<$Res>
    implements $BaseResponseDtoCopyWith<$Res> {
  factory _$$BaseResponseDtoImplCopyWith(_$BaseResponseDtoImpl value,
          $Res Function(_$BaseResponseDtoImpl) then) =
      __$$BaseResponseDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int code,
      String message,
      @JsonKey(name: 'data', readValue: readData) dynamic data});
}

/// @nodoc
class __$$BaseResponseDtoImplCopyWithImpl<$Res>
    extends _$BaseResponseDtoCopyWithImpl<$Res, _$BaseResponseDtoImpl>
    implements _$$BaseResponseDtoImplCopyWith<$Res> {
  __$$BaseResponseDtoImplCopyWithImpl(
      _$BaseResponseDtoImpl _value, $Res Function(_$BaseResponseDtoImpl) _then)
      : super(_value, _then);

  /// Create a copy of BaseResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? code = null,
    Object? message = null,
    Object? data = freezed,
  }) {
    return _then(_$BaseResponseDtoImpl(
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as int,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      data: freezed == data
          ? _value.data
          : data // ignore: cast_nullable_to_non_nullable
              as dynamic,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$BaseResponseDtoImpl implements _BaseResponseDto {
  const _$BaseResponseDtoImpl(
      {this.code = 500,
      this.message = '',
      @JsonKey(name: 'data', readValue: readData) this.data});

  factory _$BaseResponseDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$BaseResponseDtoImplFromJson(json);

  @override
  @JsonKey()
  final int code;
  @override
  @JsonKey()
  final String message;
  @override
  @JsonKey(name: 'data', readValue: readData)
  final dynamic data;

  @override
  String toString() {
    return 'BaseResponseDto(code: $code, message: $message, data: $data)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BaseResponseDtoImpl &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.message, message) || other.message == message) &&
            const DeepCollectionEquality().equals(other.data, data));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, code, message, const DeepCollectionEquality().hash(data));

  /// Create a copy of BaseResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BaseResponseDtoImplCopyWith<_$BaseResponseDtoImpl> get copyWith =>
      __$$BaseResponseDtoImplCopyWithImpl<_$BaseResponseDtoImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$BaseResponseDtoImplToJson(
      this,
    );
  }
}

abstract class _BaseResponseDto implements BaseResponseDto {
  const factory _BaseResponseDto(
          {final int code,
          final String message,
          @JsonKey(name: 'data', readValue: readData) final dynamic data}) =
      _$BaseResponseDtoImpl;

  factory _BaseResponseDto.fromJson(Map<String, dynamic> json) =
      _$BaseResponseDtoImpl.fromJson;

  @override
  int get code;
  @override
  String get message;
  @override
  @JsonKey(name: 'data', readValue: readData)
  dynamic get data;

  /// Create a copy of BaseResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BaseResponseDtoImplCopyWith<_$BaseResponseDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
