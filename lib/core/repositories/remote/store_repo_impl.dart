import 'dart:convert';

import 'package:cross_file/cross_file.dart';
import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import '../../../entities/dto/responses/store_response_dto.dart';
import '../../../utils/app_extensions.dart';
import '../../../entities/data_error.dart';
import '../../../entities/dto/responses/base_response_dto.dart';
import '../../apis/api_host.dart';
import '../../repos/remote/store_repo.dart';

class StoreRepoImpl implements StoreRepo {
  final ApiHost api;
  StoreRepoImpl({required this.api});
  @override
  Future<Either<DataError, String>> upload(XFile file) async {
    try {
      final bytes = await file.readAsBytes();
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${api.fullHost}/${api.import}/${api.stores}'),
      );
      request.headers['Content-Type'] = 'application/json';
      request.files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: file.name),
      );
      request.fields['appKey'] = '123@VietA!abc!xyz';
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200) {
        return right(response.body.toString());
      } else {
        return left(DataError(response.body.toString(), response.statusCode));
      }
    } catch (e) {
      return left(DataError(e.toString(), 500));
    }
  }

  @override
  Future<Either<DataError, BaseResponseDto>> getAll() async {
    try {
      final body = {"appKey": "123@VietA!abc!xyz"};
      final response = await http.post(
        Uri.parse('${api.fullHost}/${api.store}/${api.list}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );
      // logger.d(response.body);
      if (response.statusCode == 200) {
        final BaseResponseDto jsonResponse = BaseResponseDto.fromJson(
          json.decode(response.body),
        ).map(StoreResponseDto.fromJson);
        return right(jsonResponse);
      } else {
        return left(DataError(false, response.statusCode));
      }
    } catch (e) {
      return left(DataError(false, 500));
    }
  }
}
