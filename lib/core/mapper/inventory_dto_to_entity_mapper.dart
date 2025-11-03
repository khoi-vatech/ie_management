import 'package:ie_manament/entities/dto/responses/summarried_inventory_by_item_response_dto.dart';
import 'package:ie_manament/entities/item_inventory_entity.dart';
import 'package:ie_manament/entities/summarried_inventory_by_item_entity.dart';

import '../../entities/dto/responses/inventory_response_dto.dart';
import '../../entities/dto/responses/item_inventory_response_dto.dart';
import '../../entities/dto/responses/summarried_inventory_by_region_response_dto.dart';
import '../../entities/inventory_entity.dart';
import '../../entities/summarried_inventory_by_region_entity.dart';

class InventoryDtoToEntityMapper {
  static InventoryEntity map(InventoryResponseDto dto) {
    return InventoryEntity(
      id: dto.maKk,
      date: dto.ngayKk,
      storeId: dto.maCh,
      storeName: dto.tenCh,
      note: dto.ghiChu,
      items: dto.danhSach?.map((itemDto) => mapItem(itemDto)).toList(),
      samplingRegion: dto.samplingKhuVuc,
      samplingItems: dto.samplingSanPham,
    );
  }

  static ItemInventoryEntity mapItem(ItemInventoryResponseDto dto) {
    return ItemInventoryEntity(
      no: dto.stt,
      regionName: dto.khuVuc,
      shelf: dto.quay,
      rack: dto.ke,
      itemId: dto.maSp,
      itemName: dto.tenSp,
      barcode: dto.barcode,
      quantity: dto.soLuong,
      price: dto.gia,
      staffId: dto.maNv,
      staffName: dto.tenNv,
      inList: dto.inList,
      checkTime: dto.thoiGianKiem,
    );
  }

  static SummarriedInventoryByItemEntity mapSummarriedByItem(
    SummarriedInventoryByItemResponseDto dto,
  ) {
    return SummarriedInventoryByItemEntity(
      itemId: dto.maSp,
      itemName: dto.tenSp,
      inList: dto.inList,
      storeId: dto.maCh,
      storeName: dto.tenCh,
      checkTime: dto.thoiGianKiem,
      total: dto.tongSoLuong,
    );
  }

  static SummarriedInventoryByRegionEntity mapSummarriedByRegion(
    SummarriedInventoryByRegionResponseDto dto,
  ) {
    return SummarriedInventoryByRegionEntity(
      itemId: dto.maSp,
      itemName: dto.tenSp,
      inList: dto.inList,
      storeId: dto.maCh,
      storeName: dto.tenCh,
      region: dto.khuVuc,
      checkTime: dto.thoiGianKiem,
      total: dto.tongSoLuong,
    );
  }
}
