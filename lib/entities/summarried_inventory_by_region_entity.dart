import 'package:freezed_annotation/freezed_annotation.dart';

part 'summarried_inventory_by_region_entity.freezed.dart';
part 'summarried_inventory_by_region_entity.g.dart';

@freezed
class SummarriedInventoryByRegionEntity
    with _$SummarriedInventoryByRegionEntity {
  const factory SummarriedInventoryByRegionEntity({
    String? storeId,
    String? storeName,
    String? inList,
    String? itemId,
    String? itemName,
    String? region,
    DateTime? checkTime,
    int? total,
  }) = _SummarriedInventoryByRegionEntity;

  factory SummarriedInventoryByRegionEntity.fromJson(
    Map<String, dynamic> json,
  ) => _$SummarriedInventoryByRegionEntityFromJson(json);
}
