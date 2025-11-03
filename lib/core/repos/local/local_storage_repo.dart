import '../../../entities/sampling_item_entity.dart';
import '../../../entities/user_entity.dart';
import '../../apis/api_host.dart';

abstract class LocalStorageRepo {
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

  Future<bool> login({required UserEntity user, required DateTime time});

  Future<bool> logout();

  Future<bool> isTimeExpired();

  Future<bool> saveTempSamplingItems(
    List<SamplingItemEntity> items,
    String inventoryId,
  );
  Future<List<SamplingItemEntity>> getTempSamplingItems(String inventoryId);
  Future<bool> clearTempSamplingItems(String inventoryId);
}
