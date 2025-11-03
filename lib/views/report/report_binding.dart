// create a class HomeBinding
import 'package:get/get.dart';
import '../../../utils/app_state.dart' show AppState;

import '../../../core/repos/local/local_storage_repo.dart';
import '../../../core/repos/remote/auth_repo.dart';
import '../../../core/repos/remote/product_repo.dart';
import '../../core/repos/remote/inventory_repo.dart';
import '../../core/repos/remote/store_repo.dart';
import 'report_controller.dart';

class ReportBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ReportController>(
      () => ReportController(
        localStorageRepo: Get.find<LocalStorageRepo>(),
        appState: Get.find<AppState>(),
        productRepo: Get.find<ProductRepo>(),
        storeRepo: Get.find<StoreRepo>(),
        inventoryRepo: Get.find<InventoryRepo>(),
        authRepo: Get.find<AuthRepo>(),
      ),
    );
  }
}
