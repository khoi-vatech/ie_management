import 'package:cross_file/cross_file.dart';
import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import '../../../entities/data_error.dart';
import '../../apis/api_host.dart';
import '../../log.dart';
import '../../repos/remote/product_repo.dart';

class ProductRepoImpl implements ProductRepo {
  final ApiHost api;
  ProductRepoImpl({required this.api});
  @override
  Future<Either<DataError, String>> upload(XFile file) async {
    try {
      final bytes = await file.readAsBytes();
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${api.fullHost}/${api.import}/${api.product}'),
      );
      request.headers['Content-Type'] = 'application/json';
      request.files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: file.name),
      );
      request.fields['appKey'] = '123@VietA!abc!xyz';
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      logger.d(response.body);
      if (response.statusCode == 200) {
        return right(response.body.toString());
      } else {
        return left(DataError(response.body.toString(), response.statusCode));
      }
    } catch (e) {
      return left(DataError(e.toString(), 500));
    }
  }
}
