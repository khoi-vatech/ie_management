import 'package:freezed_annotation/freezed_annotation.dart';

import 'item_inventory_entity.dart';

part 'inventory_entity.freezed.dart';
part 'inventory_entity.g.dart';

@freezed
class InventoryEntity with _$InventoryEntity {
  const factory InventoryEntity({
    String? id,
    String? date,
    String? storeId,
    String? storeName,
    String? note,
    bool? samplingRegion,
    bool? samplingItems,
    List<ItemInventoryEntity>? items,
  }) = _InventoryEntity;

  factory InventoryEntity.fromJson(Map<String, dynamic> json) =>
      _$InventoryEntityFromJson(json);
}
