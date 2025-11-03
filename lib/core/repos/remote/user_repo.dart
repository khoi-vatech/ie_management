import 'package:cross_file/cross_file.dart';
import 'package:dartz/dartz.dart';

import '../../../entities/data_error.dart';
abstract class UserRepo {
  Future<Either<DataError, String>> upload(XFile file);
}
