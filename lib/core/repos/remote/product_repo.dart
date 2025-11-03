import 'package:cross_file/cross_file.dart';
import 'package:dartz/dartz.dart';

import '../../../entities/data_error.dart';
abstract class ProductRepo {
  Future<Either<DataError, String>> upload(XFile file);
}
