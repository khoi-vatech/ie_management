import 'package:dartz/dartz.dart';
import '../../../entities/dto/responses/base_response_dto.dart';

import '../../../entities/data_error.dart';

abstract class StockRepo {
  Future<Either<DataError, BaseResponseDto>> getByDate({
    required DateTime date,
  });
}
