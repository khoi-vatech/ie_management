import 'dart:async';
import 'dart:convert';

import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:dartz/dartz.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../core/repos/remote/inventory_repo.dart';
import '../../../entities/arguments/title_message_argument.dart';
import '../../../entities/dto/responses/inventory_response_dto.dart';
import '../../../entities/dto/responses/sampling_item_response_dto.dart';
import '../../../entities/dto/responses/store_response_dto.dart';
import '../../../entities/dto/store_entity.dart';
import '../../../entities/inventory_entity.dart';
import '../../../utils/app_enums.dart';
import '../../../utils/app_extensions.dart';
import '../../../views/report/widgets/sampling_widget.dart';
import '../../../core/repos/local/local_storage_repo.dart';
import '../../../core/repos/remote/auth_repo.dart';
import '../../../core/repos/remote/product_repo.dart';
import '../../../utils/app_state.dart';
import '../../core/log.dart';
import '../../core/mapper/inventory_dto_to_entity_mapper.dart';
import '../../core/mapper/sampling_dto_to_entity_mapper.dart';
import '../../core/mapper/store_dto_to_entity_mapper.dart';
import '../../core/pdf_services.dart';
import '../../core/repos/remote/store_repo.dart';
import '../../entities/data_error.dart';
import '../../entities/dto/requests/sampling_item_request_dto.dart';
import '../../entities/dto/responses/base_response_dto.dart';
import '../../entities/dto/responses/summarried_inventory_by_item_response_dto.dart';
import '../../entities/dto/responses/summarried_inventory_by_region_response_dto.dart';
import '../../entities/sampling_item_entity.dart';
import '../../entities/summarried_inventory_by_item_entity.dart';
import '../../entities/summarried_inventory_by_region_entity.dart';
import '../home/home_controller.dart';

class ReportController extends GetxController {
  final AppState appState;
  final AuthRepo authRepo;
  final ProductRepo productRepo;
  final StoreRepo storeRepo;
  final InventoryRepo inventoryRepo;
  final LocalStorageRepo localStorageRepo;

  final Rx<List<StoreEntity>> stores = Rx<List<StoreEntity>>([]);
  final Rx<List<StoreEntity>> selectedStores = Rx<List<StoreEntity>>([]);
  final Rx<DateTime> startDate = DateTime.now().obs;
  final Rx<DateTime> endDate = DateTime.now().obs;
  final Rx<List<InventoryEntity>> inventories = Rx<List<InventoryEntity>>([]);
  final Rx<List<InventoryEntity>> displayedInventories =
      Rx<List<InventoryEntity>>([]);
  final Rx<List<SummarriedInventoryByRegionEntity>> summarriedByRegion =
      Rx<List<SummarriedInventoryByRegionEntity>>([]);
  final Rx<List<SummarriedInventoryByItemEntity>> summarriedByItem =
      Rx<List<SummarriedInventoryByItemEntity>>([]);
  final ValueNotifier<ViewMode> viewMode = ValueNotifier(ViewMode.detailed);
  final PageController pageController = PageController();

  List<Map<String, String>> summarriesHeadersByRegion = [
    {'label': 'Khu Vực', 'key': 'region'},
    {'label': 'Cửa Hàng', 'key': 'storeName'},
    {'label': 'Mã SP', 'key': 'itemId'},
    {'label': 'Tên SP', 'key': 'itemName'},
    {'label': 'Slg', 'key': 'total'},
    {'label': 'Thời gian kiểm', 'key': 'checkTime'},
    {'label': 'InList', 'key': 'inList'},
  ];
  List<Map<String, String>> summarriesHeadersByItem = [
    {'label': 'Cửa Hàng', 'key': 'storeName'},
    {'label': 'Mã SP', 'key': 'itemId'},
    {'label': 'Tên SP', 'key': 'itemName'},
    {'label': 'Slg', 'key': 'total'},
    {'label': 'Thời gian kiểm', 'key': 'checkTime'},
    {'label': 'InList', 'key': 'inList'},
  ];

  RxMap<String, bool?> sortStateRegion = RxMap<String, bool?>(
    {},
  ); // key: field, value: ascending

  RxMap<String, bool?> sortStateItem = RxMap<String, bool?>(
    {},
  ); // key: field, value: ascending

  final pageDirection = ValueNotifier<PageDirection>(PageDirection.next);

  ValueNotifier<List<bool>> isExpandedList = ValueNotifier<List<bool>>([]);
  MultiSelectController<StoreEntity> multiSelectController =
      MultiSelectController([]);

  ValueNotifier<bool> isLoading = ValueNotifier(false);
  ValueNotifier<bool> isOpened = ValueNotifier(false);
  ValueNotifier<bool> showConfirmBeforeClose = ValueNotifier<bool>(false);

  RxInt page = 1.obs;
  RxInt pageSize = 10.obs;
  RxInt total = 0.obs;

  ReportController({
    required this.appState,
    required this.authRepo,
    required this.productRepo,
    required this.storeRepo,
    required this.inventoryRepo,
    required this.localStorageRepo,
  });

  @override
  Future<void> onInit() async {
    super.onInit();
    await getAllStore();
    viewMode.addListener(() {
      pageController.jumpToPage(ViewMode.values.indexOf(viewMode.value));
    });
    page.listen((value) {
      if (inventories.value.isEmpty) {
        displayedInventories.value = [];
        return;
      }
      displayedInventories.value = inventories.value
          .skip((value - 1) * pageSize.value)
          .take(pageSize.value)
          .toList();
      displayedInventories.refresh();
    });
    if (Get.isRegistered<HomeController>()) {
      final homeController = Get.find<HomeController>();
      homeController.isOpened.addListener(() {
        isOpened.value = homeController.isOpened.value;
      });
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    multiSelectController.dispose();
    isOpened.dispose();
    showConfirmBeforeClose.dispose();
    isLoading.dispose();
    super.onClose();
  }

  void login() async {}

  void selectStores(List<StoreEntity>? stores) {
    selectedStores.value = stores ?? [];
    selectedStores.refresh();
  }

  void onPageChanged(int newPage) {
    page.value = newPage;
  }

  Future<void> getAllStore() async {
    final res = await storeRepo.getAll();
    res.fold((l) => logger.e('Error: ${l.message}'), (r) {
      if (r.data is List<StoreResponseDto>) {
        stores.value = (r.data as List<StoreResponseDto>)
            .map((dto) => StoreDtoToEntityMapper.map(dto))
            .toList();
      } else {
        logger.e('Data is not a list of StoreResponseDto');
      }
    });
  }

  Future<void> getAllInventory() async {
    isLoading.value = true;
    await getInventories();
    await getSummarriedInventoryByRegion();
    await getSummarriedInventoryByItem();
    isLoading.value = false;
  }

  Future<void> getInventories() async {
    final res = await inventoryRepo.getByDate(
      storeIds: selectedStores.value.map((store) => store.id!).toList(),
      startDate: startDate.value,
      endDate: endDate.value,
    );
    res.fold((l) => logger.e('Error: ${l.message}'), (r) {
      if (r.data is List<InventoryResponseDto>) {
        inventories.value = (r.data as List<InventoryResponseDto>)
            .map(InventoryDtoToEntityMapper.map)
            .toList();
      } else {
        inventories.value = [];
        logger.e('Data is not a list of InventoryResponseDto');
      }
      isExpandedList.value = List.filled(
        inventories.value.length,
        false,
        growable: true,
      );
      total.value = inventories.value.length;
      inventories.refresh();
      if (page.value == 1) {
        displayedInventories.value = inventories.value
            .take(pageSize.value)
            .toList();
        return;
      }
      page.value = 1;
    });
  }

  Future<void> getSummarriedInventoryByRegion() async {
    final res = await inventoryRepo.getSummarriedByDateByRegion(
      storeIds: selectedStores.value.map((store) => store.id!).toList(),
      startDate: startDate.value,
      endDate: endDate.value,
    );
    res.fold((l) => logger.e('Error: ${l.message}'), (r) {
      if (r.data is List) {
        if ((r.data as List).isNotEmpty) {
          if ((r.data as List).first
              is SummarriedInventoryByRegionResponseDto) {
            summarriedByRegion.value =
                (r.data as List<SummarriedInventoryByRegionResponseDto>)
                    .map(InventoryDtoToEntityMapper.mapSummarriedByRegion)
                    .toList();
            summarriedByRegion.refresh();
            return;
          }
        }
      } else {
        summarriedByRegion.value = [];
        logger.e(
          'Data is not a list of SummarriedInventoryByRegionResponseDto',
        );
        summarriedByRegion.refresh();
        return;
      }
      summarriedByRegion.refresh();
    });
  }

  Future<void> getSummarriedInventoryByItem() async {
    final res = await inventoryRepo.getSummarriedByDateByItem(
      storeIds: selectedStores.value.map((store) => store.id!).toList(),
      startDate: startDate.value,
      endDate: endDate.value,
    );
    res.fold((l) => logger.e('Error: ${l.message}'), (r) {
      if (r.data is List) {
        if ((r.data as List).isNotEmpty) {
          if ((r.data as List).first is SummarriedInventoryByItemResponseDto) {
            summarriedByItem.value =
                (r.data as List<SummarriedInventoryByItemResponseDto>)
                    .map(InventoryDtoToEntityMapper.mapSummarriedByItem)
                    .toList();
            summarriedByItem.refresh();
            return;
          }
        }
      } else {
        summarriedByItem.value = [];
        logger.e('Data is not a list of SummarriedInventoryByItemResponseDto');
        summarriedByItem.refresh();
        return;
      }
      summarriedByItem.refresh();
    });
  }

  Future<void> exportReport(
    InventoryEntity inventory, {
    bool report = false,
    bool inList = false,
  }) async {
    if (inventory.items?.isEmpty == true) {
      return;
    }
    // Generate CSV content
    final csvBuffer = StringBuffer();
    if (report) {
      csvBuffer.writeln(
        'Mã SP,Cửa Hàng,Barcode,Khu Vực,Quầy,Kệ,Tên SP,Slg,Giá,Thời gian kiểm',
      );
    }
    for (var item in inventory.items!) {
      if (report) {
        if (inList == item.isInList) {
          csvBuffer.writeln(
            '${item.itemId},${inventory.storeId},"${item.barcode}",${item.regionName},${item.shelf},${item.rack},${item.itemName},${item.quantity},${item.price},"${item.checkTime?.toyyyyMMddhhmmssWithSlash}"',
          );
        }
      } else {
        csvBuffer.writeln(
          '"1","${item.shelf}","",1,1,"","${item.barcode}",${item.price},${item.quantity},0,0,0,"${item.checkTime?.toyyyyMMddhhmmssWithSlash}"',
        );
      }
    }
    final bom = utf8.encode('\uFEFF'); // Byte Order Mark
    final contentBytes = utf8.encode(csvBuffer.toString());
    final bytes = Uint8List.fromList(bom + contentBytes);
    final nameFile = report
        ? '${inList ? 'matched' : 'unmatched'}_report-${inventory.id}.csv'
        : '60002-${inventory.storeId}gendat.csv';
    // Save the file using FileSaver
    await FileSaver.instance.saveFile(
      name: nameFile,
      bytes: bytes,
      mimeType: MimeType.csv,
    );
  }

  Future<void> exportPdf(InventoryEntity inventory) async {
    if (inventory.items?.isEmpty == true) {
      return;
    }
    // Generate PDF content
    final pdfFile = await PdfServices.generateTable(inventory);
    final now = DateTime.now().toyyyyMMdd;
    await FileSaver.instance.saveFile(
      name: '${inventory.id} $now.pdf',
      bytes: pdfFile,
      mimeType: MimeType.pdf,
    );
  }

  Future<void> exportSampling(
    InventoryEntity inventory,
    List<SamplingItemEntity> samplingItems,
  ) async {
    if (samplingItems.isEmpty) {
      return;
    }
    // Generate PDF content
    final pdfFile = await PdfServices.generateSamplingTable(
      inventory,
      samplingItems,
    );
    final now = DateTime.now().toyyyyMMdd;
    await FileSaver.instance.saveFile(
      name: 'sampling-${inventory.id} $now.pdf',
      bytes: pdfFile,
      mimeType: MimeType.pdf,
    );
  }

  Future<void> onUploadSampling(
    BuildContext context,
    InventoryEntity inventory,
    List<SamplingItemEntity> samplingItems,
  ) async {
    isLoading.value = true;
    final items = samplingItems
        .map(
          (item) => SamplingItemRequestDto(
            maKk: inventory.id,
            maSp: item.id,
            soLuong: item.samplingQuantity,
            khuvuc: item.region,
            quay: item.shelf,
            ke: item.rack,
          ),
        )
        .toList();

    final response = await inventoryRepo.uploadSampling(items);
    isLoading.value = false;

    response.fold(
      (l) => context.push(
        DialogNav.ok.path,
        extra: TitleMessageArgument(
          title: 'Upload Thất Bại',
          message: 'Lỗi xảy ra: ${l.message}',
        ),
      ),
      (r) {
        if (r.code == 100) {
          context.push(
            DialogNav.ok.path,
            extra: TitleMessageArgument(
              title: 'Upload Thành Công',
              message: 'Đã upload mẫu kiểm kê thành công.',
            ),
          );
        } else {
          context.push(
            DialogNav.ok.path,
            extra: TitleMessageArgument(
              title: 'Upload Thất Bại',
              message: 'Lỗi xảy ra: ${r.code} - ${r.message}',
            ),
          );
        }
      },
    );
  }

  Future<List<SamplingItemEntity>?> onGetSamplingItems(
    BuildContext context,
    InventoryEntity inventory,
  ) async {
    isLoading.value = true;
    final response = await inventoryRepo.getSamplingItems(inventory.id ?? '');
    isLoading.value = false;

    return response.fold(
      (l) {
        context.push(
          DialogNav.ok.path,
          extra: TitleMessageArgument(
            title: 'Lấy Dữ Liệu Thất Bại',
            message: 'Lỗi xảy ra: ${l.message}',
          ),
        );
        return null;
      },
      (r) {
        if (r.code != 100) {
          if (r.code == 900) return null;
          context.push(
            DialogNav.ok.path,
            extra: TitleMessageArgument(
              title: 'Lấy Dữ Liệu Thất Bại',
              message: 'Lỗi xảy ra: ${r.code} - ${r.message}',
            ),
          );
          return null;
        }
        if (r.data is List) {
          if ((r.data as List).isNotEmpty) {
            if ((r.data as List).first is SamplingItemResponseDto) {
              final samplingItems = (r.data as List<SamplingItemResponseDto>)
                  .map(SamplingDtoToEntityMapper.map)
                  .toList();
              return samplingItems;
            }
          }
        }
        return null;
      },
    );
  }

  Future<void> onDeleteSamplingItem(
    BuildContext context,
    InventoryEntity inventory,
    SamplingItemEntity item,
  ) async {
    isLoading.value = true;
    final response = await inventoryRepo.deleteSamplingItem(
      inventory.id ?? '',
      item.id ?? '',
      item.region ?? '',
      item.shelf ?? '',
      item.rack ?? '',
    );
    isLoading.value = false;
    response.fold(
      (l) => context.push(
        DialogNav.ok.path,
        extra: TitleMessageArgument(
          title: 'Xóa Thất Bại',
          message: 'Lỗi xảy ra: ${l.message}',
        ),
      ),
      (r) {
        if (r.code == 100) {
          context.push(
            DialogNav.ok.path,
            extra: TitleMessageArgument(
              title: 'Xóa Thành Công',
              message: 'Đã xóa Sampling thành công.',
            ),
          );
        } else {
          context.push(
            DialogNav.ok.path,
            extra: TitleMessageArgument(
              title: 'Xóa Thất Bại',
              message: 'Lỗi xảy ra: ${r.code} - ${r.message}',
            ),
          );
        }
      },
    );
  }

  Future<void> onDeleteSamplingItems(
    BuildContext context,
    InventoryEntity inventory,
    List<SamplingItemEntity> items,
  ) async {
    final List<Future<Either<DataError, BaseResponseDto>>> futures = items.map((
      item,
    ) {
      return inventoryRepo.deleteSamplingItem(
        inventory.id ?? '',
        item.id ?? '',
        item.region ?? '',
        item.shelf ?? '',
        item.rack ?? '',
      );
    }).toList();
    isLoading.value = true;
    final responses = await Future.wait(futures);
    isLoading.value = false;
    List<String> successMessages = [];
    List<String> errorMessages = [];
    for (var response in responses) {
      response.fold((l) => errorMessages.add('Lỗi xảy ra: ${l.message}'), (r) {
        if (r.code == 100) {
          successMessages.add('Đã xóa Sampling thành công.');
        } else {
          errorMessages.add('Lỗi xảy ra: ${r.code} - ${r.message}');
        }
      });
    }
    if (successMessages.length == futures.length && context.mounted) {
      await context.push(
        DialogNav.ok.path,
        extra: TitleMessageArgument(
          title: 'Xóa Thành Công',
          message: 'Đã xóa tất cả các mục Sampling thành công.',
        ),
      );
    } else {
      String combinedMessage = '';
      if (successMessages.isNotEmpty) {
        combinedMessage += successMessages.join('\n');
      }
      if (errorMessages.isNotEmpty) {
        if (combinedMessage.isNotEmpty) {
          combinedMessage += '\n';
        }
        combinedMessage += errorMessages.join('\n');
      }
      if (context.mounted) {
        await context.push(
          DialogNav.ok.path,
          extra: TitleMessageArgument(
            title: 'Kết Quả Xóa Sampling',
            message: combinedMessage,
          ),
        );
      }
    }
  }

  void showDrawer(InventoryEntity inventory) {
    if (Get.isRegistered<HomeController>()) {
      final homeController = Get.find<HomeController>();
      homeController.showDrawer(
        SamplingWidget(
          inventory: inventory,
          onExportPdf: exportSampling,
          onUploadSampling: onUploadSampling,
          onGetSamplingItems: onGetSamplingItems,
          onDeleteSamplingItem: onDeleteSamplingItem,
          onDeleteSamplingItems: onDeleteSamplingItems,
          isLoading: isLoading,
          hasSamplingItems: (hasItems) {
            showConfirmBeforeClose.value = hasItems;
          },
        ),
        guard: showConfirmBeforeClose,
      );
    }
  }
}
