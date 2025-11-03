import '../../../entities/user_entity.dart';

import '../../../entities/sampling_item_entity.dart';
import '../../apis/api_host.dart';
import '../../local_storage/local_storage_services.dart';
import '../../repos/local/local_storage_repo.dart';

class LocalStorageRepoImpl implements LocalStorageRepo {
  final LocalStorageServices localStorage;

  LocalStorageRepoImpl({required this.localStorage});

  @override
  Future<bool> clearApi() async {
    return await localStorage.clearApi();
  }

  @override
  Future<ApiHost?> getApi() async {
    return await localStorage.getApi();
  }

  @override
  Future<bool> saveApi(ApiHost api) async {
    return await localStorage.saveApi(api);
  }

  @override
  Future<bool> clearTempSamplingItems(String inventoryId) async {
    return await localStorage.clearTempSamplingItems(inventoryId);
  }

  @override
  Future<List<SamplingItemEntity>> getTempSamplingItems(
    String inventoryId,
  ) async {
    return localStorage.getTempSamplingItems(inventoryId);
  }

  @override
  Future<bool> saveTempSamplingItems(
    List<SamplingItemEntity> items,
    String inventoryId,
  ) async {
    return await localStorage.saveTempSamplingItems(items, inventoryId);
  }

  @override
  Future<bool> clearTime() {
    return localStorage.clearTime();
  }

  @override
  Future<DateTime?> getTime() {
    return localStorage.getTime();
  }

  @override
  Future<bool> login({required UserEntity user, required DateTime time}) async {
    final userSaved = await saveUser(user);
    final timeSaved = await saveTime(time);
    return userSaved && timeSaved;
  }

  @override
  Future<bool> logout() async {
    final userCleared = await clearUser();
    final timeCleared = await clearTime();
    return userCleared && timeCleared;
  }

  @override
  Future<bool> isTimeExpired() {
    return localStorage.isTimeExpired();
  }

  @override
  Future<bool> saveTime(DateTime timeExpired) {
    return localStorage.saveTime(timeExpired);
  }

  @override
  Future<bool> clearUser() {
    return localStorage.clearUser();
  }

  @override
  Future<UserEntity?> getUser() {
    return localStorage.getUser();
  }

  @override
  Future<bool> saveUser(UserEntity user) {
    return localStorage.saveUser(user);
  }
  
  @override
  Future<bool> clearTheme() {
    return localStorage.clearTheme();
  }
  
  @override
  Future<bool> getTheme() {
    return localStorage.getTheme();
  }
  
  @override
  Future<bool> saveTheme(bool isDarkMode) {
    return localStorage.saveTheme(isDarkMode);
  }
}
