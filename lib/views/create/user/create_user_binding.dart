// create a class HomeBinding
import 'package:get/get.dart';
import '../../../core/repos/remote/user_repo.dart';
import '../../../utils/app_state.dart' show AppState;

import '../../../core/repos/local/local_storage_repo.dart';
import '../../../core/repos/remote/auth_repo.dart';
import 'create_user_controller.dart';

class CreateUserBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CreateUserController>(
      () => CreateUserController(
        localStorageRepo: Get.find<LocalStorageRepo>(),
        appState: Get.find<AppState>(),
        userRepo: Get.find<UserRepo>(),
        authRepo: Get.find<AuthRepo>(),
      ),
    );
  }
}
