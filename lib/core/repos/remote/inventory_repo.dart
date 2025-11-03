import 'package:dartz/dartz.dart';
import '../../../entities/dto/responses/base_response_dto.dart';

import '../../../entities/data_error.dart';
import '../../../entities/dto/requests/sampling_item_request_dto.dart';

abstract class InventoryRepo {
  Future<Either<DataError, BaseResponseDto>> getByDate({
    required DateTime startDate,
    required DateTime endDate,
    required List<String> storeIds,
  });
  Future<Either<DataError, BaseResponseDto>> getSummarriedByDateByRegion({
    required DateTime startDate,
    required DateTime endDate,
    required List<String> storeIds,
  });
  Future<Either<DataError, BaseResponseDto>> getSummarriedByDateByItem({
    required DateTime startDate,
    required DateTime endDate,
    required List<String> storeIds,
  });
  Future<Either<DataError, BaseResponseDto>> uploadSampling(
    List<SamplingItemRequestDto> items,
  );
  Future<Either<DataError, BaseResponseDto>> getSamplingItems(
    String inventoryId,
  );
  Future<Either<DataError, BaseResponseDto>> deleteSamplingItem(
    String inventoryId,
    String itemId,
    String region,
    String shelf,
    String rack,
  );
}
