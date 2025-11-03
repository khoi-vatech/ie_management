import 'dart:developer';
import 'package:get/get.dart';
import '../../../core/apis/api_host.dart';
import '../../../core/repos/remote/auth_repo.dart';
import '../../../core/repos/remote/inventory_repo.dart';
import '../../utils/app_state.dart';
import '../local_storage/local_storage_services.dart';
import '../repos/local/local_storage_repo.dart';
import '../repos/remote/product_repo.dart';
import '../repos/remote/stock_repo.dart';
import '../repos/remote/store_repo.dart';
import '../repos/remote/user_repo.dart';
import '../repositories/local/local_storage_repo_impl.dart';
import '../repositories/remote/auth_repo_impl.dart';
import '../repositories/remote/inventory_repo_impl.dart';
import '../repositories/remote/product_repo_impl.dart';
import '../repositories/remote/stock_repo_impl.dart';
import '../repositories/remote/store_repo_impl.dart';
import '../repositories/remote/user_repo_impl.dart';

class AppRepos {
  static Future<void> init() async {
    log('Starting AppRepos...', name: 'AppRepos');
    Get.lazyPut<LocalStorageRepo>(
      () =>
          LocalStorageRepoImpl(localStorage: Get.find<LocalStorageServices>()),
      fenix: true,
    );
    final localStorageRepo = Get.find<LocalStorageRepo>();
    final isDarkMode = await localStorageRepo.getTheme();
    final time = await localStorageRepo.isTimeExpired()
        ? null
        : await localStorageRepo.getTime();
    final user = await localStorageRepo.getUser();
    final appState = Get.find<AppState>();
    appState.setDarkMode(isDarkMode);
    if (user != null && time != null) {
      appState.set(user: user, time: time);
    }

    Get.lazyPut<AuthRepo>(
      () => AuthRepoImpl(api: Get.find<ApiHost>()),
      fenix: true,
    );
    Get.lazyPut<ProductRepo>(
      () => ProductRepoImpl(api: Get.find<ApiHost>()),
      fenix: true,
    );
    Get.lazyPut<StoreRepo>(
      () => StoreRepoImpl(api: Get.find<ApiHost>()),
      fenix: true,
    );
    Get.lazyPut<InventoryRepo>(
      () => InventoryRepoImpl(api: Get.find<ApiHost>()),
      fenix: true,
    );
    Get.lazyPut<UserRepo>(
      () => UserRepoImpl(api: Get.find<ApiHost>()),
      fenix: true,
    );
    Get.lazyPut<StockRepo>(
      () => StockRepoImpl(api: Get.find<ApiHost>()),
      fenix: true,
    );
    log('All app repos started! ✅', name: 'AppRepos');
  }
}
