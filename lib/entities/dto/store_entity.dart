import 'package:freezed_annotation/freezed_annotation.dart';

part 'store_entity.freezed.dart';
part 'store_entity.g.dart';

@freezed
class StoreEntity with _$StoreEntity {
  const factory StoreEntity({
    String? id,
    String? name,
    String? type,
    String? phone,
    String? address,
    String? representative,
    String? creator,
    String? createdAt,
    String? updatedBy,
    String? updatedAt,
  }) = _StoreEntity;

  factory StoreEntity.fromJson(Map<String, dynamic> json) =>
      _$StoreEntityFromJson(json);
}
