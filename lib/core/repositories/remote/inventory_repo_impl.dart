import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import '../../../entities/dto/requests/sampling_item_request_dto.dart';
import '../../../entities/dto/responses/base_response_dto.dart';
import '../../../entities/dto/responses/inventory_response_dto.dart';
import '../../../entities/dto/responses/summarried_inventory_by_region_response_dto.dart';
import '../../../utils/app_extensions.dart';
import '../../../entities/data_error.dart';
import '../../../entities/dto/responses/sampling_item_response_dto.dart';
import '../../../entities/dto/responses/summarried_inventory_by_item_response_dto.dart';
import '../../apis/api_host.dart';
import '../../repos/remote/inventory_repo.dart';

class InventoryRepoImpl implements InventoryRepo {
  final ApiHost api;
  InventoryRepoImpl({required this.api});
  @override
  Future<Either<DataError, BaseResponseDto>> getByDate({
    required DateTime startDate,
    required DateTime endDate,
    required List<String> storeIds,
  }) async {
    try {
      final body = {
        'appKey': '123@VietA!abc!xyz',
        'tuNgay': startDate.toyyyyMMdd,
        'denNgay': endDate.toyyyyMMdd,
        'maChs': storeIds,
      };
      final response = await http.post(
        Uri.parse('${api.fullHost}/${api.inventory}/${api.list}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );
      if (response.statusCode == 200) {
        final BaseResponseDto jsonResponse = BaseResponseDto.fromJson(
          json.decode(response.body),
        ).map(InventoryResponseDto.fromJson);
        return right(jsonResponse);
      } else {
        return left(DataError(response.body.toString(), response.statusCode));
      }
    } catch (e) {
      return left(DataError(e.toString(), 500));
    }
  }

  @override
  Future<Either<DataError, BaseResponseDto>> getSummarriedByDateByRegion({
    required DateTime startDate,
    required DateTime endDate,
    required List<String> storeIds,
  }) async {
    try {
      final body = {
        'appKey': '123@VietA!abc!xyz',
        'tuNgay': startDate.toyyyyMMdd,
        'denNgay': endDate.toyyyyMMdd,
        'maChs': storeIds,
        'modeReport': 'khuvuc',
      };
      final response = await http.post(
        Uri.parse('${api.fullHost}/${api.inventory}/${api.report}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );
      if (response.statusCode == 200) {
        final BaseResponseDto jsonResponse = BaseResponseDto.fromJson(
          json.decode(response.body),
        ).map(SummarriedInventoryByRegionResponseDto.fromJson);
        return right(jsonResponse);
      } else {
        return left(DataError(false, response.statusCode));
      }
    } catch (e) {
      return left(DataError(false, 500));
    }
  }

  @override
  Future<Either<DataError, BaseResponseDto>> getSummarriedByDateByItem({
    required DateTime startDate,
    required DateTime endDate,
    required List<String> storeIds,
  }) async {
    try {
      final body = {
        'appKey': '123@VietA!abc!xyz',
        'tuNgay': startDate.toyyyyMMdd,
        'denNgay': endDate.toyyyyMMdd,
        'maChs': storeIds,
        'modeReport': 'sanpham',
      };
      final response = await http.post(
        Uri.parse('${api.fullHost}/${api.inventory}/${api.report}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );
      if (response.statusCode == 200) {
        final BaseResponseDto jsonResponse = BaseResponseDto.fromJson(
          json.decode(response.body),
        ).map(SummarriedInventoryByItemResponseDto.fromJson);
        return right(jsonResponse);
      } else {
        return left(DataError(false, response.statusCode));
      }
    } catch (e) {
      return left(DataError(false, 500));
    }
  }

  @override
  Future<Either<DataError, BaseResponseDto>> uploadSampling(
    List<SamplingItemRequestDto> items,
  ) async {
    try {
      final body = {
        'appKey': '123@VietA!abc!xyz',
        'maNv': '',
        'tenNv': '',
        'danhsach': items.map((item) => item.toJson()).toList(),
      };
      final response = await http.post(
        Uri.parse('${api.fullHost}/${api.inventory}/${api.uploadSampling}'),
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

  @override
  Future<Either<DataError, BaseResponseDto>> getSamplingItems(
    String inventoryId,
  ) async {
    try {
      final body = {'appKey': '123@VietA!abc!xyz', 'maKk': inventoryId};
      final response = await http.post(
        Uri.parse('${api.fullHost}/${api.inventory}/${api.getSamplingItems}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );
      if (response.statusCode == 200) {
        final BaseResponseDto jsonResponse = BaseResponseDto.fromJson(
          json.decode(response.body),
        ).map(SamplingItemResponseDto.fromJson);
        return right(jsonResponse);
      } else {
        return left(DataError(response.body.toString(), response.statusCode));
      }
    } catch (e) {
      return left(DataError(e.toString(), 500));
    }
  }

  @override
  Future<Either<DataError, BaseResponseDto>> deleteSamplingItem(
    String inventoryId,
    String itemId,
    String region,
    String shelf,
    String rack,
  ) async {
    try {
      final body = {
        'appKey': '123@VietA!abc!xyz',
        'maKk': inventoryId,
        'maSp': itemId,
        'khuVuc': region,
        'quay': shelf,
        'ke': rack,
      };
      final response = await http.post(
        Uri.parse('${api.fullHost}/${api.inventory}/${api.deleteSamplingItem}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );
      if (response.statusCode == 200) {
        final BaseResponseDto jsonResponse = BaseResponseDto.fromJson(
          json.decode(response.body),
        );
        return right(jsonResponse);
      } else {
        return left(DataError(false, response.statusCode));
      }
    } catch (e) {
      return left(DataError(false, 500));
    }
  }
}
