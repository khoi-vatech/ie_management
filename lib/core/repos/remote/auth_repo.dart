import 'package:dartz/dartz.dart';
import '../../../entities/dto/responses/base_response_dto.dart';

import '../../../entities/data_error.dart';

abstract class AuthRepo {
  Future<Either<DataError, BaseResponseDto>> login({
    required String username,
    required String password,
  });
}
