import 'package:freezed_annotation/freezed_annotation.dart';

part 'sampling_item_entity.freezed.dart';
part 'sampling_item_entity.g.dart';

@freezed
class SamplingItemEntity with _$SamplingItemEntity {
  const factory SamplingItemEntity({
    String? id,
    String? name,
    String? barcode,
    int? quantity,
    int? samplingQuantity,
    double? price,
    String? region,
    String? shelf,
    String? rack,
    @Default(true) bool isLocallyAdded,
  }) = _SamplingItemEntity;

  factory SamplingItemEntity.fromJson(Map<String, dynamic> json) =>
      _$SamplingItemEntityFromJson(json);
}
