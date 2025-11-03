import 'package:cross_file/cross_file.dart';
import 'package:dartz/dartz.dart';
import '../../../entities/dto/responses/base_response_dto.dart';

import '../../../entities/data_error.dart';
abstract class StoreRepo {
  Future<Either<DataError, String>> upload(XFile file);
  Future<Either<DataError, BaseResponseDto>> getAll();
}
