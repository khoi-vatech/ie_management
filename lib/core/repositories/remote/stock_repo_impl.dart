import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;

import '../../../entities/data_error.dart';
import '../../../entities/dto/responses/base_response_dto.dart';
import '../../../utils/app_extensions.dart';
import '../../apis/api_host.dart';
import '../../repos/remote/stock_repo.dart';

class StockRepoImpl implements StockRepo {
  final ApiHost api;
  StockRepoImpl({required this.api});

  @override
  Future<Either<DataError, BaseResponseDto>> getByDate({
    required DateTime date,
  }) async {
    try {
      final body = {'appKey': '123@VietA!abc!xyz', 'ngay': date.toyyyyMMdd};
      final response = await http.post(
        Uri.parse('${api.fullHost}/${api.stock}/${api.reportStock}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );
      if (response.statusCode == 200) {
        final BaseResponseDto jsonResponse = BaseResponseDto.fromJson(
          json.decode(response.body),
        );
        return right(jsonResponse);
      } else {
        return left(DataError(response.body.toString(), response.statusCode));
      }
    } catch (e) {
      return left(DataError(e.toString(), 500));
    }
  }
}
