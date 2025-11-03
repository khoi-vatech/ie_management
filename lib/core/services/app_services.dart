import 'dart:developer';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../local_storage/local_storage_services.dart';

class AppServices {
  static Future<void> init() async {
    log('Starting AppServices...', name: 'AppServices');
    await Get.putAsync<SharedPreferences>(() async {
      return await SharedPreferences.getInstance();
    });
    Get.lazyPut<LocalStorageServices>(
      () => LocalStorageServicesImpl(
        sharedPreferences: Get.find<SharedPreferences>(),
      ),
    );
    log('All app services started! ✅', name: 'AppServices');
  }
}
