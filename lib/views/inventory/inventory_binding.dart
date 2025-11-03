// create a class HomeBinding
import 'package:get/get.dart';

import '../../../core/repos/local/local_storage_repo.dart';
import '../../../core/repos/remote/auth_repo.dart';
import '../../../utils/app_state.dart' show AppState;
import '../../core/repos/remote/inventory_repo.dart';
import '../../core/repos/remote/stock_repo.dart';
import 'inventory_controller.dart';

class InventoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InventoryController>(
      () => InventoryController(
        localStorageRepo: Get.find<LocalStorageRepo>(),
        appState: Get.find<AppState>(),
        stockRepo: Get.find<StockRepo>(),
        inventoryRepo: Get.find<InventoryRepo>(),
        authRepo: Get.find<AuthRepo>(),
      ),
    );
  }
}
