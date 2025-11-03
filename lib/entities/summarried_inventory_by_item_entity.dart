import 'package:freezed_annotation/freezed_annotation.dart';

part 'summarried_inventory_by_item_entity.freezed.dart';
part 'summarried_inventory_by_item_entity.g.dart';

@freezed
class SummarriedInventoryByItemEntity with _$SummarriedInventoryByItemEntity {
  const factory SummarriedInventoryByItemEntity({
    String? storeId,
    String? storeName,
    String? inList,
    String? itemId,
    String? itemName,
    DateTime? checkTime,
    int? total,
  }) = _SummarriedInventoryByItemEntity;

  factory SummarriedInventoryByItemEntity.fromJson(Map<String, dynamic> json) =>
      _$SummarriedInventoryByItemEntityFromJson(json);
}
