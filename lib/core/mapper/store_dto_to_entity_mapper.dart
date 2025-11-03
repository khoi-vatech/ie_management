import '../../entities/dto/responses/store_response_dto.dart';
import '../../entities/dto/store_entity.dart';

class StoreDtoToEntityMapper {
  static StoreEntity map(StoreResponseDto dto) {
    return StoreEntity(
      id: dto.maCh,
      name: dto.tenCh,
      type: dto.loai,
      phone: dto.sdt,
      address: dto.diaChi,
      representative: dto.nguoiDaiDien,
      creator: dto.nguoiTao,
      createdAt: dto.ngayTao,
      updatedBy: dto.nguoiCapNhat,
      updatedAt: dto.ngayCapNhat,
    );
  }
}
