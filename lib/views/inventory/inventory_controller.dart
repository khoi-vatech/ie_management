import 'dart:async';
import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:ie_manament/core/log.dart';
import 'package:ie_manament/core/repos/remote/stock_repo.dart';

import '../../../core/repos/local/local_storage_repo.dart';
import '../../../core/repos/remote/auth_repo.dart';
import '../../../core/repos/remote/inventory_repo.dart';
import '../../../entities/arguments/title_message_argument.dart';
import '../../../entities/dto/responses/sampling_item_response_dto.dart';
import '../../../entities/inventory_entity.dart';
import '../../../utils/app_enums.dart';
import '../../../utils/app_extensions.dart';
import '../../../utils/app_state.dart';
import '../../../views/report/widgets/sampling_widget.dart';
import '../../core/mapper/sampling_dto_to_entity_mapper.dart';
import '../../core/pdf_services.dart';
import '../../entities/data_error.dart';
import '../../entities/dto/requests/sampling_item_request_dto.dart';
import '../../entities/dto/responses/base_response_dto.dart';
import '../../entities/sampling_item_entity.dart';
import '../home/home_controller.dart';

class InventoryController extends GetxController {
  final AppState appState;
  final AuthRepo authRepo;
  final StockRepo stockRepo;
  final InventoryRepo inventoryRepo;
  final LocalStorageRepo localStorageRepo;

  final Rx<DateTime> date = DateTime.now().obs;
  final Rx<List<InventoryEntity>> inventories = Rx<List<InventoryEntity>>([]);
  final Rx<List<InventoryEntity>> displayedInventories =
      Rx<List<InventoryEntity>>([]);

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

  ValueNotifier<bool> isLoading = ValueNotifier(false);
  ValueNotifier<bool> isOpened = ValueNotifier(false);
  ValueNotifier<bool> showConfirmBeforeClose = ValueNotifier<bool>(false);

  RxInt page = 1.obs;
  RxInt pageSize = 10.obs;
  RxInt total = 0.obs;

  InventoryController({
    required this.appState,
    required this.authRepo,
    required this.stockRepo,
    required this.inventoryRepo,
    required this.localStorageRepo,
  });

  @override
  Future<void> onInit() async {
    super.onInit();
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
    isOpened.dispose();
    showConfirmBeforeClose.dispose();
    isLoading.dispose();
    super.onClose();
  }

  void login() async {}

  void onPageChanged(int newPage) {
    page.value = newPage;
  }

  Future<void> getAllInventory() async {
    isLoading.value = true;
    await getInventoryByDate();
    isLoading.value = false;
  }

  Future<void> getInventoryByDate() async {
    final response = await stockRepo.getByDate(date: date.value);

    response.fold(
      (l) {
        logger.e('Error fetching stock by date: ${l.message}');
      },
      (r) {
        logger.i('$r');
      },
    );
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
