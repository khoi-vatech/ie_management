import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import '../../../entities/dto/responses/base_response_dto.dart';
import '../../../entities/dto/responses/user_response_dto.dart';
import '../../../utils/app_extensions.dart';
import '../../../entities/data_error.dart';
import '../../apis/api_host.dart';
import '../../log.dart';
import '../../repos/remote/auth_repo.dart';

class AuthRepoImpl implements AuthRepo {
  final ApiHost api;
  AuthRepoImpl({required this.api});
  @override
  Future<Either<DataError, BaseResponseDto>> login({
    required String username,
    required String password,
  }) async {
    try {
      final body = json.encode({
        'appKey': '123@VietA!abc!xyz',
        'user': username,
        'pass': password,
      });
      final response = await http.post(
        Uri.parse('${api.fullHost}/${api.login}'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
      logger.d(response.body);
      if (response.statusCode == 200) {
        final BaseResponseDto jsonResponse = BaseResponseDto.fromJson(
          json.decode(response.body),
        ).map(UserResponseDto.fromJson);
        return right(jsonResponse);
      } else {
        return left(DataError(response.body.toString(), response.statusCode));
      }
    } catch (e) {
      return left(DataError(e.toString(), 500));
    }
  }
}