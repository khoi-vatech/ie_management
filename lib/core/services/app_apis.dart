import 'dart:developer';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../utils/app_state.dart';
import '../apis/api_host.dart';
import '../local_storage/local_storage_services.dart';
import '../log.dart';

class AppApis {
  static Future<void> init() async {
    log('Starting AppApis...', name: 'AppApis');
    final api = await Get.find<LocalStorageServices>().getApi();
    final existingApi =
        await getApiBaseUrl() ??
        ApiHost(
          port: api?.port ?? ApiHost().port,
          domain: api?.domain ?? ApiHost().domain,
          useHttps: api?.useHttps ?? ApiHost().useHttps,
        );
    Get.put<ApiHost>(existingApi, permanent: true);

    Get.put(AppState(), permanent: true);
    log('All app api started! ✅', name: 'AppApis');
  }

  static Future<ApiHost?> getApiBaseUrl() async {
    try {
      // ✅ Fetch trực tiếp từ /config/config.json trên server IIS
      final uri = Uri.parse('../config/config.json')
          // thêm timestamp để tránh cache từ disk
          .replace(
            queryParameters: {
              'cb': DateTime.now().millisecondsSinceEpoch.toString(),
            },
          );

      final response = await http.get(
        uri,
        headers: {'Cache-Control': 'no-cache', 'Pragma': 'no-cache'},
      );

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        // ✅ Parse JSON thành model
        return ApiHost.fromJson(response.body);
      } else {
        logger.e('⚠️ Lỗi tải config: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      logger.e('❌ Lỗi khi đọc config.json: $e');
      return null;
    }
  }
}
