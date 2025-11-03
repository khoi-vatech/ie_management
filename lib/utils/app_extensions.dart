import '../entities/sampling_item_entity.dart';
import '../entities/dto/responses/base_response_dto.dart';
import '../entities/inventory_entity.dart';
import '../entities/item_inventory_entity.dart';
import 'app_constants.dart';

extension DateTimeX on DateTime? {
  /// Format: yyyy-MM-dd
  String get toyyyyMMdd {
    if (this == null) return '';
    return '${this!.year}-${this!.month.toString().padLeft(2, '0')}-${this!.day.toString().padLeft(2, '0')}';
  }

  /// Format: dd/MM/yyyy
  String get toddMMyyyy {
    return '${this!.day.toString().padLeft(2, '0')}/${this!.month.toString().padLeft(2, '0')}/${this!.year}';
  }

  /// Format: yyyyMMddhhmmss
  String get toyyyyMMddhhmmss {
    if (this == null) return '';
    return '${this!.year}${this!.month.toString().padLeft(2, '0')}${this!.day.toString().padLeft(2, '0')}${this!.hour.toString().padLeft(2, '0')}${this!.minute.toString().padLeft(2, '0')}${this!.second.toString().padLeft(2, '0')}';
  }

  /// Format: dd/MM/yyyy hh:mm:ss
  String get toyyyyMMddhhmmssWithSlash {
    if (this == null) return '';
    return '${this!.year}/${this!.month.toString().padLeft(2, '0')}/${this!.day.toString().padLeft(2, '0')} ${this!.hour.toString().padLeft(2, '0')}:${this!.minute.toString().padLeft(2, '0')}:${this!.second.toString().padLeft(2, '0')}';
  }

  /// Format: yyyyMMddhhmmss
  String get tohhmmssddMMyyyy {
    if (this == null) return '';
    return '${this!.hour.toString().padLeft(2, '0')}:${this!.minute.toString().padLeft(2, '0')}:${this!.second.toString().padLeft(2, '0')} ${this!.day.toString().padLeft(2, '0')}/${this!.month.toString().padLeft(2, '0')}/${this!.year}';
  }
}

extension StringX on String {
  DateTime? get toDate {
    if (isEmpty || length != 8) return null;
    final year = int.tryParse(substring(0, 4));
    final month = int.tryParse(substring(4, 6));
    final day = int.tryParse(substring(6, 8));
    if (year == null || month == null || day == null) return null;
    return DateTime(year, month, day);
  }

  String? get toDateIb {
    if (isEmpty) return null;
    return replaceAll('-', '');
  }
}

extension StringNullableX on String? {
  String get orEmpty => this ?? '';

  String? get toLatin {
    if (this == null) return null;
    String result = this!;
    CharsConstants.vnToLatin.forEach((key, value) {
      result = result.replaceAll(key, value);
    });
    return result;
  }
}

extension DoubleNullableX on double? {
  String? get toCurrency {
    if (this == null) return null;
    return this!
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }
}

extension BaseResponseDtoX on BaseResponseDto {
  BaseResponseDto map<T>(T Function(Map<String, dynamic>) mapper) {
    try {
      if (data is List) {
        final List<T> mappedData = (data as List)
            .map((e) => mapper(e))
            .toList();

        return BaseResponseDto(data: mappedData, code: code, message: message);
      }
      final T mappedData = mapper(data as Map<String, dynamic>);
      return BaseResponseDto(data: mappedData, code: code, message: message);
    } catch (_) {
      return this;
    }
  }
}

extension ListX<T> on List<T> {
  List<T> insertIf(bool condition, int index, T element) {
    if (condition) {
      insert(index, element);
    }
    return this;
  }
}

extension InventoryEntityX on InventoryEntity {
  Map<String, Map<String, Map<String, List<ItemInventoryEntity>>>>
  get toNestedMap {
    final Map<String, Map<String, Map<String, List<ItemInventoryEntity>>>>
    data = {};

    for (var item in items ?? <ItemInventoryEntity>[]) {
      data.putIfAbsent(item.regionName ?? '', () => {});
      data[item.regionName ?? '']!.putIfAbsent(item.shelf ?? '', () => {});
      data[item.regionName ?? '']![item.shelf ?? '']!.putIfAbsent(
        item.rack ?? '',
        () => [],
      );
      data[item.regionName ?? '']![item.shelf ?? '']![item.rack ?? '']!.add(
        item,
      );
    }
    // Sort the nested map by keys at each level
    final sortedData =
        Map<
          String,
          Map<String, Map<String, List<ItemInventoryEntity>>>
        >.fromEntries(
          data.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
        );

    sortedData.forEach((regionKey, shelfMap) {
      final sortedShelfMap =
          Map<String, Map<String, List<ItemInventoryEntity>>>.fromEntries(
            shelfMap.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
          );
      sortedShelfMap.forEach((shelfKey, rackMap) {
        final sortedRackMap =
            Map<String, List<ItemInventoryEntity>>.fromEntries(
              rackMap.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
            );
        sortedShelfMap[shelfKey] = sortedRackMap;
      });
      sortedData[regionKey] = sortedShelfMap;
    });

    data
      ..clear()
      ..addAll(sortedData);
    return data;
  }
}

extension ItemInventoryEntityX on ItemInventoryEntity {
  bool get isInList {
    if (inList?.isEmpty ?? false) return false;
    return inList!.contains('y') || inList!.contains('Y');
  }
}

extension ListSamplingItemEntityX on List<SamplingItemEntity> {
  int? get totalQuantity {
    int? total;
    for (var item in this) {
      total = (total ?? 0) + (item.quantity ?? 0);
    }
    return total;
  }

  int get differences {
    int total = 0;
    for (var item in this) {
      if (item.samplingQuantity != null &&
          item.quantity != null &&
          item.samplingQuantity != item.quantity) {
        total += 1;
      }
    }
    return total;
  }

  double? get totalAmount {
    double? total;
    for (var item in this) {
      total = (total ?? 0) + ((item.price ?? 0) * (item.quantity ?? 0));
    }
    return total;
  }

  String? get totalAmountCurrency {
    return totalAmount.toCurrency;
  }

  Map<String, Map<String, Map<String, List<SamplingItemEntity>>>>
  get toNestedMap {
    final Map<String, Map<String, Map<String, List<SamplingItemEntity>>>> data =
        {};

    for (var item in this) {
      data.putIfAbsent(item.region ?? '', () => {});
      data[item.region ?? '']!.putIfAbsent(item.shelf ?? '', () => {});
      data[item.region ?? '']![item.shelf ?? '']!.putIfAbsent(
        item.rack ?? '',
        () => [],
      );
      data[item.region ?? '']![item.shelf ?? '']![item.rack ?? '']!.add(item);
    }
    // Sort the nested map by keys at each level
    final sortedData =
        Map<
          String,
          Map<String, Map<String, List<SamplingItemEntity>>>
        >.fromEntries(
          data.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
        );

    sortedData.forEach((regionKey, shelfMap) {
      final sortedShelfMap =
          Map<String, Map<String, List<SamplingItemEntity>>>.fromEntries(
            shelfMap.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
          );
      sortedShelfMap.forEach((shelfKey, rackMap) {
        final sortedRackMap = Map<String, List<SamplingItemEntity>>.fromEntries(
          rackMap.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
        );
        sortedShelfMap[shelfKey] = sortedRackMap;
      });
      sortedData[regionKey] = sortedShelfMap;
    });

    data
      ..clear()
      ..addAll(sortedData);
    return data;
  }
}

extension ListItemInventoryEntityX on List<ItemInventoryEntity> {
  int? get totalQuantity {
    int? total;
    for (var item in this) {
      total = (total ?? 0) + (item.quantity ?? 0);
    }
    return total;
  }

  double? get totalAmount {
    double? total;
    for (var item in this) {
      total = (total ?? 0) + ((item.price ?? 0) * (item.quantity ?? 0));
    }
    return total;
  }

  List<SamplingItemEntity> get toComparingItems {
    return map((e) {
      return SamplingItemEntity(
        barcode: e.barcode,
        quantity: e.quantity,
        price: e.price,
      );
    }).toList();
  }

  String? get totalAmountCurrency {
    return totalAmount.toCurrency;
  }

  List<ItemInventoryEntity> get sumSameItemsAndRegions {
    if (isEmpty) return [];
    final Map<String, ItemInventoryEntity> itemMap = {};
    for (var item in this) {
      final key =
          '${item.itemId}-${item.regionName}-${item.shelf}-${item.rack}';
      if (itemMap.containsKey(key)) {
        itemMap[key] = itemMap[key]!.copyWith(
          quantity: (itemMap[key]!.quantity ?? 0) + (item.quantity ?? 0),
        );
      } else {
        itemMap[key] = ItemInventoryEntity(
          itemId: item.itemId,
          itemName: item.itemName,
          barcode: item.barcode,
          quantity: item.quantity,
          price: item.price,
          regionName: item.regionName,
          shelf: item.shelf,
          rack: item.rack,
          inList: item.inList,
          checkTime: item.checkTime,
        );
      }
    }
    return itemMap.values.toList();
  }
}
