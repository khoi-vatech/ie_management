import 'package:freezed_annotation/freezed_annotation.dart';

part 'item_inventory_entity.freezed.dart';
part 'item_inventory_entity.g.dart';

@freezed
class ItemInventoryEntity with _$ItemInventoryEntity {
  const factory ItemInventoryEntity({
    int? no,
    String? regionName,
    String? shelf,
    String? rack,
    String? itemId,
    String? itemName,
    String? barcode,
    int? quantity,
    double? price,
    String? inList,
    DateTime? checkTime,
    String? staffId,
    String? staffName,
  }) = _ItemInventoryEntity;

  factory ItemInventoryEntity.fromJson(Map<String, dynamic> json) =>
      _$ItemInventoryEntityFromJson(json);
}