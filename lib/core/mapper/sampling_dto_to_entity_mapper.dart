import '../../entities/sampling_item_entity.dart';

import '../../entities/dto/responses/sampling_item_response_dto.dart';

class SamplingDtoToEntityMapper {
  static SamplingItemEntity map(SamplingItemResponseDto dto) {
    return SamplingItemEntity(
      id: dto.maSp,
      name: dto.tenSp,
      barcode: dto.barcode,
      price: dto.gia,
      quantity: dto.slgKiemKe,
      samplingQuantity: dto.slgSampling,
      region: dto.khuVuc,
      shelf: dto.quay,
      rack: dto.ke,
      isLocallyAdded: false,
    );
  }
}
