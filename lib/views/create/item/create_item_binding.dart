// create a class HomeBinding
import 'package:get/get.dart';
import '../../../utils/app_state.dart' show AppState;

import '../../../core/repos/local/local_storage_repo.dart';
import '../../../core/repos/remote/auth_repo.dart';
import '../../../core/repos/remote/product_repo.dart';
import 'create_item_controller.dart';

class CreateItemBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CreateItemController>(
      () => CreateItemController(
        localStorageRepo: Get.find<LocalStorageRepo>(),
        appState: Get.find<AppState>(),
        productRepo: Get.find<ProductRepo>(),
        authRepo: Get.find<AuthRepo>(),
      ),
    );
  }
}
