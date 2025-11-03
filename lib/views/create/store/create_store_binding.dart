// create a class HomeBinding
import 'package:get/get.dart';
import '../../../utils/app_state.dart' show AppState;

import '../../../core/repos/local/local_storage_repo.dart';
import '../../../core/repos/remote/auth_repo.dart';
import '../../../core/repos/remote/store_repo.dart';
import 'create_store_controller.dart';

class CreateStoreBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CreateStoreController>(
      () => CreateStoreController(
        localStorageRepo: Get.find<LocalStorageRepo>(),
        appState: Get.find<AppState>(),
        storeRepo: Get.find<StoreRepo>(),
        authRepo: Get.find<AuthRepo>(),
      ),
    );
  }
}
