// create a class HomeBinding
import 'package:get/get.dart';

import '../../core/repos/local/local_storage_repo.dart';
import '../../core/repos/remote/auth_repo.dart';
import '../../utils/app_state.dart';
import '../create/item/create_item_binding.dart';
import '../create/item/create_item_controller.dart';
import '../create/store/create_store_binding.dart';
import '../create/store/create_store_controller.dart';
import '../create/user/create_user_binding.dart';
import '../create/user/create_user_controller.dart';
import '../inventory/inventory_binding.dart';
import '../inventory/inventory_controller.dart';
import '../report/report_binding.dart';
import '../report/report_controller.dart';
import 'home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(
      () => HomeController(
        localStorageRepo: Get.find<LocalStorageRepo>(),
        appState: Get.find<AppState>(),
        authRepo: Get.find<AuthRepo>(),
      ),
    );
    if (!Get.isRegistered<CreateItemController>()) {
      CreateItemBinding().dependencies();
    }
    if (!Get.isRegistered<CreateStoreController>()) {
      CreateStoreBinding().dependencies();
    }
    if (!Get.isRegistered<CreateUserController>()) {
      CreateUserBinding().dependencies();
    }
    if (!Get.isRegistered<ReportController>()) {
      ReportBinding().dependencies();
    }
    if (!Get.isRegistered<InventoryController>()) {
      InventoryBinding().dependencies();
    }
  }
}
