import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../../entities/sampling_item_entity.dart';
import '../../entities/user_entity.dart';
import '../apis/api_host.dart';

abstract class LocalStorageServices {
  Future<bool> saveApi(ApiHost api);
  Future<ApiHost?> getApi();
  Future<bool> clearApi();

  Future<bool> saveTheme(bool isDarkMode);
  Future<bool> getTheme();
  Future<bool> clearTheme();

  Future<bool> saveUser(UserEntity user);
  Future<UserEntity?> getUser();
  Future<bool> clearUser();

  Future<bool> saveTime(DateTime timeExpired);
  Future<DateTime?> getTime();
  Future<bool> clearTime();
  Future<bool> isTimeExpired();

  Future<bool> saveTempSamplingItems(
    List<SamplingItemEntity> items,
    String inventoryId,
  );
  List<SamplingItemEntity> getTempSamplingItems(String inventoryId);
  Future<bool> clearTempSamplingItems(String inventoryId);
}

class LocalStorageServicesImpl implements LocalStorageServices {
  final SharedPreferences sharedPreferences;
  LocalStorageServicesImpl({required this.sharedPreferences});

  @override
  Future<bool> saveApi(ApiHost api) async {
    return await sharedPreferences.setString('api_host', api.toJson());
  }

  @override
  Future<ApiHost?> getApi() async {
    final apiJson = sharedPreferences.getString('api_host');
    return (apiJson?.isNotEmpty ?? false) ? ApiHost.fromJson(apiJson!) : null;
  }

  @override
  Future<bool> clearApi() async {
    return await sharedPreferences.remove('api_host');
  }

  @override
  Future<bool> saveTempSamplingItems(
    List<SamplingItemEntity> items,
    String inventoryId,
  ) async {
    final itemsJson = items.map((e) => e.toJson()).toList();
    return await sharedPreferences.setString(
      'temp_sampling_items_$inventoryId',
      jsonEncode(itemsJson),
    );
  }

  @override
  List<SamplingItemEntity> getTempSamplingItems(String inventoryId) {
    final itemsJson = sharedPreferences.getString(
      'temp_sampling_items_$inventoryId',
    );
    return itemsJson != null
        ? (jsonDecode(itemsJson) as List)
              .map(
                (e) =>
                    SamplingItemEntity.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList()
        : [];
  }

  @override
  Future<bool> clearTempSamplingItems(String inventoryId) async {
    return await sharedPreferences.remove('temp_sampling_items_$inventoryId');
  }

  @override
  Future<bool> clearUser() async {
    return await sharedPreferences.remove('user');
  }

  @override
  Future<UserEntity?> getUser() async {
    final userJson = sharedPreferences.getString('user');
    return (userJson?.isNotEmpty ?? false)
        ? UserEntity.fromJson(jsonDecode(userJson!))
        : null;
  }

  @override
  Future<bool> saveUser(UserEntity user) async {
    return await sharedPreferences.setString('user', jsonEncode(user.toJson()));
  }

  @override
  Future<bool> clearTime() async {
    return await sharedPreferences.remove('auth_time');
  }

  @override
  Future<DateTime?> getTime() async {
    final timeString = sharedPreferences.getString('auth_time');
    if (timeString != null) {
      return DateTime.tryParse(timeString);
    }
    return null;
  }

  @override
  Future<bool> isTimeExpired() async {
    final time = await getTime();
    final user = await getUser();
    if (user == null || time == null) return true;
    return DateTime.now().isAfter(time);
  }

  @override
  Future<bool> saveTime(DateTime time) async {
    return await sharedPreferences.setString(
      'auth_time',
      time.toIso8601String(),
    );
  }

  @override
  Future<bool> clearTheme() {
    return sharedPreferences.remove('dark_mode');
  }

  @override
  Future<bool> getTheme() async {
    return sharedPreferences.getBool('dark_mode') ?? false;
  }

  @override
  Future<bool> saveTheme(bool isDarkMode) {
    return sharedPreferences.setBool('dark_mode', isDarkMode);
  }
}
